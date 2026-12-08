import 'dart:async';

import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../core/constants.dart';
import '../core/errors.dart';
import '../core/json_utils.dart';
import '../core/strings.dart';
import '../features/notification_form/domain/models/notification_enums.dart';
import '../features/notification_form/domain/models/notification_request.dart';
import '../features/notification_history/domain/history_interfaces.dart';
import '../features/notification_history/domain/notification_log_entry.dart';
import 'notification_service.dart';

/// What happened when a notification was submitted.
enum SendOutcome {
  /// Shown immediately.
  sent,

  /// Scheduled for a future time.
  scheduled,

  /// A progress notification started running.
  progressStarted,
}

/// Orchestrates sending notifications and records everything in history.
///
/// Responsibilities:
/// - decides between showing, scheduling and running progress,
/// - drives progress notifications with a periodic timer,
/// - turns [NotificationInteraction]s into log entries and performs
///   follow-up work (for example cancelling progress from the notification).
///
/// It depends only on the [NotificationService], [HistoryRecorder] and
/// [ProgressTracker] interfaces, so it can be tested with fakes.
class NotificationSimulator {
  /// Creates a simulator.
  ///
  /// [now] and [idGenerator] can be replaced in tests.
  NotificationSimulator({
    required NotificationService service,
    required HistoryRecorder history,
    required ProgressTracker progress,
    DateTime Function()? now,
    String Function()? idGenerator,
  }) : _service = service,
       _history = history,
       _progress = progress,
       _now = now ?? DateTime.now,
       _idGenerator = idGenerator ?? const Uuid().v4;

  final NotificationService _service;
  final HistoryRecorder _history;
  final ProgressTracker _progress;
  final DateTime Function() _now;
  final String Function() _idGenerator;

  final Map<String, NotificationRequest> _requests = {};
  final Map<String, _ProgressRun> _runs = {};
  final Map<String, Timer> _delayTimers = {};
  StreamSubscription<NotificationInteraction>? _subscription;
  bool _disposed = false;

  static final DateFormat _timeFormat = DateFormat('MMM d, HH:mm:ss');

  /// Starts listening for interactions and handles the interaction that
  /// launched the app, if any.
  Future<void> start() async {
    _subscription ??= _service.interactions.listen(handleInteraction);
    final launch = await _service.getLaunchInteraction();
    if (launch != null) handleInteraction(launch);
  }

  /// Whether a progress notification with [notificationId] is running.
  bool isProgressRunning(String notificationId) =>
      _runs.containsKey(notificationId);

  /// Sends [request] and records it in history.
  ///
  /// Returns what happened. Throws a [NotificationException] (after logging
  /// a failed entry) when the notification could not be shown or
  /// scheduled.
  Future<SendOutcome> send(NotificationRequest request) async {
    _requests[request.id] = request;
    _history.recordRequest(request);
    try {
      final at = request.scheduledAt;
      final now = _now();
      if (at != null && at.isAfter(now)) {
        return await _schedule(request, at, at.difference(now));
      }
      if (request.type == NotificationType.withProgress) {
        _startProgress(request);
        return SendOutcome.progressStarted;
      }
      final report = await _service.show(request);
      _log(request.id, NotificationStatus.sent, _sentEvent(request));
      _logWarnings(request.id, report.warnings);
      return SendOutcome.sent;
    } on NotificationException catch (error) {
      _log(
        request.id,
        NotificationStatus.failed,
        Strings.eventFailed(error.message),
      );
      rethrow;
    } on Object catch (error) {
      _log(
        request.id,
        NotificationStatus.failed,
        Strings.eventFailed('$error'),
      );
      throw NotificationException(Strings.errorUnexpected, cause: error);
    }
  }

  Future<SendOutcome> _schedule(
    NotificationRequest request,
    DateTime at,
    Duration delay,
  ) async {
    final time = _timeFormat.format(at);
    if (request.type == NotificationType.withProgress) {
      // Progress needs a live timer, so the delay is handled in the app.
      _log(
        request.id,
        NotificationStatus.scheduled,
        Strings.eventProgressDelayed(time),
      );
      _delayTimers[request.id] = Timer(delay, () {
        _delayTimers.remove(request.id);
        _startProgress(request);
      });
      return SendOutcome.scheduled;
    }

    final report = await _service.schedule(request);
    _log(
      request.id,
      NotificationStatus.scheduled,
      Strings.eventScheduled(time, report.exact ?? true),
    );
    _logWarnings(request.id, report.warnings);
    _delayTimers[request.id] = Timer(delay, () {
      _delayTimers.remove(request.id);
      _log(
        request.id,
        NotificationStatus.sent,
        Strings.eventScheduledDelivered,
      );
    });
    return SendOutcome.scheduled;
  }

  String _sentEvent(NotificationRequest request) {
    final config = request.advancedConfig;
    if (config != null && config.has(AdvancedSubType.grouped)) {
      return Strings.eventSentGroup(config.groupCount, config.groupKey ?? '');
    }
    return Strings.eventSent;
  }

  // ---------------------------------------------------------------------------
  // Progress
  // ---------------------------------------------------------------------------

  void _startProgress(NotificationRequest request) {
    final config = request.progressConfig!;
    final run = _ProgressRun(request);
    _runs[request.id] = run;
    _log(
      request.id,
      NotificationStatus.inProgress,
      Strings.eventProgressStarted(
        config.estimatedDurationSeconds,
        config.mode.label.toLowerCase(),
      ),
    );
    _progress.update(request.id, _snapshot(request, 0));
    _enqueue(
      run,
      const ProgressUpdate(
        percent: 0,
        phase: ProgressPhase.running,
        isFirst: true,
      ),
    );
    run.timer = Timer.periodic(config.updateInterval, (_) => _tick(run));
  }

  void _tick(_ProgressRun run) {
    final config = run.request.progressConfig!;
    run.ticks++;
    final elapsedMs = run.ticks * config.updateIntervalMs;
    final totalMs = config.estimatedDurationSeconds * 1000;
    if (elapsedMs >= totalMs) {
      _finishProgress(run, ProgressPhase.completed);
      return;
    }
    final percent = (elapsedMs * 100 ~/ totalMs).clamp(0, 99);
    if (percent == run.lastPercent) return;
    run.lastPercent = percent;
    _progress.update(run.request.id, _snapshot(run.request, percent));
    // An indeterminate bar animates by itself: no need to refresh it.
    if (config.mode == ProgressMode.determinate) {
      _enqueue(
        run,
        ProgressUpdate(percent: percent, phase: ProgressPhase.running),
      );
    }
  }

  void _finishProgress(
    _ProgressRun run,
    ProgressPhase phase, {
    bool fromNotification = false,
  }) {
    run.timer?.cancel();
    _runs.remove(run.request.id);
    _progress.remove(run.request.id);
    final completed = phase == ProgressPhase.completed;
    _enqueue(
      run,
      ProgressUpdate(percent: completed ? 100 : run.lastPercent, phase: phase),
    );
    if (completed) {
      _log(
        run.request.id,
        NotificationStatus.completed,
        Strings.eventProgressCompleted(
          run.request.progressConfig!.completionText,
        ),
      );
    } else {
      _log(
        run.request.id,
        NotificationStatus.cancelled,
        fromNotification
            ? Strings.eventProgressCancelledFromNotification
            : Strings.eventProgressCancelled,
      );
    }
  }

  /// Serializes updates so a late update never overwrites the final state.
  void _enqueue(_ProgressRun run, ProgressUpdate update) {
    run.queue = run.queue.then((_) async {
      if (_disposed) return;
      try {
        await _service.updateProgress(run.request, update);
      } on Object catch (error) {
        if (!run.reportedError) {
          run.reportedError = true;
          _log(
            run.request.id,
            NotificationStatus.warning,
            Strings.eventFailed('$error'),
          );
        }
      }
    });
  }

  ProgressSnapshot _snapshot(NotificationRequest request, int percent) =>
      ProgressSnapshot(
        percent: percent,
        indeterminate:
            request.progressConfig?.mode == ProgressMode.indeterminate,
      );

  /// Cancels the running (or delayed) progress notification with
  /// [notificationId].
  ///
  /// [fromNotification] records that the user pressed the notification's
  /// cancel action. Does nothing when no progress is running.
  void cancelProgress(String notificationId, {bool fromNotification = false}) {
    final delayed = _delayTimers.remove(notificationId);
    if (delayed != null) {
      delayed.cancel();
      _log(
        notificationId,
        NotificationStatus.cancelled,
        Strings.eventProgressCancelled,
      );
      return;
    }
    final run = _runs[notificationId];
    if (run == null) return;
    _finishProgress(
      run,
      ProgressPhase.cancelled,
      fromNotification: fromNotification,
    );
  }

  /// Cancels every running progress notification and pending in-app timer.
  ///
  /// Used when history is cleared.
  void cancelAllRunning() {
    for (final id in _delayTimers.keys.toList()) {
      cancelProgress(id);
    }
    for (final id in _runs.keys.toList()) {
      cancelProgress(id);
    }
  }

  // ---------------------------------------------------------------------------
  // Interactions
  // ---------------------------------------------------------------------------

  /// Records [interaction] in history and performs follow-up work.
  void handleInteraction(NotificationInteraction interaction) {
    final id = interaction.notificationId;
    final request = _requests[id];
    switch (interaction) {
      case NotificationTapped():
        final payload = _describePayload(interaction.payload);
        _log(
          id,
          NotificationStatus.tapped,
          interaction.launchedApp
              ? Strings.eventLaunchedApp
              : payload == null
              ? Strings.eventTapped
              : Strings.eventTappedWithPayload(payload),
        );
      case NotificationActionPressed(:final actionId):
        final option = request?.optionById(actionId);
        if (option == null) {
          _log(
            id,
            NotificationStatus.actionPressed,
            Strings.eventUnknownAction(actionId),
          );
          return;
        }
        final result = switch (option.actionType) {
          OptionActionType.openApp => Strings.actionResultOpenApp,
          OptionActionType.dismiss => Strings.actionResultDismiss,
          OptionActionType.custom => Strings.actionResultCustom,
        };
        if (option.actionType == OptionActionType.dismiss) {
          unawaited(_service.cancel(id));
        }
        _log(
          id,
          NotificationStatus.actionPressed,
          Strings.eventAction(option.label, option.actionType.id, result),
        );
      case NotificationReplied(:final text):
        _log(
          id,
          NotificationStatus.replied,
          text.trim().isEmpty
              ? Strings.eventReplyEmpty
              : Strings.eventReply(text),
        );
      case ProgressCancelRequested():
        cancelProgress(id, fromNotification: true);
    }
  }

  /// Returns the user-defined part of [payload] as compact JSON, or `null`
  /// when there is none.
  String? _describePayload(Map<String, dynamic> payload) {
    final visible = <String, dynamic>{
      for (final entry in payload.entries)
        if (entry.key == NotificationIds.payloadAdditionalInfoKey ||
            entry.key == NotificationIds.payloadCustomKey)
          entry.key: entry.value,
    };
    return visible.isEmpty ? null : JsonUtils.compact(visible);
  }

  // ---------------------------------------------------------------------------
  // Logging
  // ---------------------------------------------------------------------------

  void _log(String notificationId, NotificationStatus status, String event) {
    if (_disposed) return;
    _history.recordEntry(
      NotificationLogEntry(
        id: _idGenerator(),
        notificationId: notificationId,
        status: status,
        event: event,
        timestamp: _now(),
      ),
    );
  }

  void _logWarnings(String notificationId, List<String> warnings) {
    for (final warning in warnings) {
      _log(notificationId, NotificationStatus.warning, warning);
    }
  }

  /// Stops all timers and stops listening for interactions.
  Future<void> dispose() async {
    _disposed = true;
    for (final run in _runs.values) {
      run.timer?.cancel();
    }
    for (final timer in _delayTimers.values) {
      timer.cancel();
    }
    _runs.clear();
    _delayTimers.clear();
    await _subscription?.cancel();
    _subscription = null;
  }
}

/// Mutable state of one running progress notification.
class _ProgressRun {
  _ProgressRun(this.request);

  final NotificationRequest request;
  Timer? timer;
  int ticks = 0;
  int lastPercent = 0;
  bool reportedError = false;
  Future<void> queue = Future<void>.value();
}
