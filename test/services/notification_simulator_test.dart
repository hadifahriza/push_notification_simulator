import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:push_notification_simulator/core/errors.dart';
import 'package:push_notification_simulator/core/strings.dart';
import 'package:push_notification_simulator/features/notification_form/domain/models/notification_enums.dart';
import 'package:push_notification_simulator/features/notification_form/domain/models/notification_option.dart';
import 'package:push_notification_simulator/features/notification_form/domain/models/notification_request.dart';
import 'package:push_notification_simulator/features/notification_form/domain/models/progress_config.dart';
import 'package:push_notification_simulator/features/notification_history/domain/history_interfaces.dart';
import 'package:push_notification_simulator/features/notification_history/domain/notification_log_entry.dart';
import 'package:push_notification_simulator/services/notification_service.dart';
import 'package:push_notification_simulator/services/notification_simulator.dart';

import '../helpers/fake_notification_service.dart';

class _RecordingHistory implements HistoryRecorder {
  final List<NotificationRequest> requests = [];
  final List<NotificationLogEntry> entries = [];

  List<NotificationStatus> statusesFor(String id) => [
    for (final entry in entries)
      if (entry.notificationId == id) entry.status,
  ];

  @override
  void recordRequest(NotificationRequest request) => requests.add(request);

  @override
  void recordEntry(NotificationLogEntry entry) => entries.add(entry);
}

class _RecordingProgress implements ProgressTracker {
  final Map<String, ProgressSnapshot> active = {};

  @override
  void update(String notificationId, ProgressSnapshot snapshot) =>
      active[notificationId] = snapshot;

  @override
  void remove(String notificationId) => active.remove(notificationId);
}

void main() {
  final now = DateTime(2026, 6, 1, 12);
  late FakeNotificationService service;
  late _RecordingHistory history;
  late _RecordingProgress progress;
  late NotificationSimulator simulator;
  var idCounter = 0;

  NotificationRequest request({
    String id = 'n1',
    NotificationType type = NotificationType.normal,
    List<NotificationOption> options = const [],
    ProgressConfig? progressConfig,
    DateTime? scheduledAt,
  }) => NotificationRequest(
    id: id,
    type: type,
    title: 'Title',
    body: 'Body',
    options: options,
    progressConfig: progressConfig,
    scheduledAt: scheduledAt,
    createdAt: now,
  );

  setUp(() {
    service = FakeNotificationService();
    history = _RecordingHistory();
    progress = _RecordingProgress();
    simulator = NotificationSimulator(
      service: service,
      history: history,
      progress: progress,
      now: () => now,
      idGenerator: () => 'entry-${idCounter++}',
    );
  });

  tearDown(() => simulator.dispose());

  test('shows a normal notification and logs it as sent', () async {
    final outcome = await simulator.send(request());
    expect(outcome, SendOutcome.sent);
    expect(service.shown.single.id, 'n1');
    expect(history.requests.single.id, 'n1');
    expect(history.statusesFor('n1'), [NotificationStatus.sent]);
  });

  test('logs warnings reported by the service', () async {
    service.warnings = ['image failed'];
    await simulator.send(request());
    expect(history.statusesFor('n1'), [
      NotificationStatus.sent,
      NotificationStatus.warning,
    ]);
  });

  test('logs a failed entry and rethrows when the service fails', () async {
    service.failWith = const NotificationException('boom');
    await expectLater(
      simulator.send(request()),
      throwsA(isA<NotificationException>()),
    );
    expect(history.statusesFor('n1'), [NotificationStatus.failed]);
    expect(history.entries.single.event, Strings.eventFailed('boom'));
  });

  test('schedules future notifications and logs delivery time', () {
    fakeAsync((async) {
      final at = now.add(const Duration(seconds: 30));
      SendOutcome? outcome;
      simulator.send(request(scheduledAt: at)).then((o) => outcome = o);
      async.flushMicrotasks();

      expect(outcome, SendOutcome.scheduled);
      expect(service.scheduled.single.id, 'n1');
      expect(service.shown, isEmpty);
      expect(history.statusesFor('n1'), [NotificationStatus.scheduled]);

      async.elapse(const Duration(seconds: 30));
      expect(history.statusesFor('n1'), [
        NotificationStatus.scheduled,
        NotificationStatus.sent,
      ]);
    });
  });

  group('progress', () {
    const config = ProgressConfig(
      estimatedDurationSeconds: 2,
      updateIntervalMs: 500,
      completionText: 'Done',
    );

    test('runs from 0 to 100 percent and completes', () {
      fakeAsync((async) {
        simulator.send(
          request(type: NotificationType.withProgress, progressConfig: config),
        );
        async.flushMicrotasks();
        expect(progress.active['n1']?.percent, 0);
        expect(simulator.isProgressRunning('n1'), isTrue);

        async.elapse(const Duration(seconds: 1));
        expect(progress.active['n1']?.percent, 50);

        async.elapse(const Duration(seconds: 1));
        expect(simulator.isProgressRunning('n1'), isFalse);
        expect(progress.active, isEmpty);

        final percents = service.progressUpdates.map((u) => u.percent).toList();
        expect(percents, [0, 25, 50, 75, 100]);
        expect(service.progressUpdates.first.isFirst, isTrue);
        expect(service.progressUpdates.last.phase, ProgressPhase.completed);
        expect(history.statusesFor('n1'), [
          NotificationStatus.inProgress,
          NotificationStatus.completed,
        ]);
        expect(
          history.entries.last.event,
          Strings.eventProgressCompleted('Done'),
        );
      });
    });

    test('can be cancelled from the app', () {
      fakeAsync((async) {
        simulator.send(
          request(type: NotificationType.withProgress, progressConfig: config),
        );
        async.elapse(const Duration(milliseconds: 600));
        simulator.cancelProgress('n1');
        async.elapse(const Duration(seconds: 5));

        expect(service.progressUpdates.last.phase, ProgressPhase.cancelled);
        expect(
          service.progressUpdates.where(
            (u) => u.phase != ProgressPhase.running,
          ),
          hasLength(1),
          reason: 'no updates after cancellation',
        );
        expect(history.statusesFor('n1').last, NotificationStatus.cancelled);
      });
    });

    test('can be cancelled from the notification action', () {
      fakeAsync((async) {
        simulator.start();
        simulator.send(
          request(type: NotificationType.withProgress, progressConfig: config),
        );
        async.flushMicrotasks();
        service.emit(const ProgressCancelRequested(notificationId: 'n1'));
        async.flushMicrotasks();

        expect(simulator.isProgressRunning('n1'), isFalse);
        expect(
          history.entries.last.event,
          Strings.eventProgressCancelledFromNotification,
        );
      });
    });

    test('indeterminate progress only sends the first and last update', () {
      fakeAsync((async) {
        simulator.send(
          request(
            type: NotificationType.withProgress,
            progressConfig: config.copyWith(mode: ProgressMode.indeterminate),
          ),
        );
        async.elapse(const Duration(seconds: 3));
        expect(service.progressUpdates.map((u) => u.phase), [
          ProgressPhase.running,
          ProgressPhase.completed,
        ]);
      });
    });

    test('a delayed progress notification starts after the delay', () {
      fakeAsync((async) {
        simulator.send(
          request(
            type: NotificationType.withProgress,
            progressConfig: config,
            scheduledAt: now.add(const Duration(seconds: 10)),
          ),
        );
        async.flushMicrotasks();
        expect(history.statusesFor('n1'), [NotificationStatus.scheduled]);
        expect(service.progressUpdates, isEmpty);

        async.elapse(const Duration(seconds: 10));
        expect(simulator.isProgressRunning('n1'), isTrue);

        simulator.cancelAllRunning();
        expect(simulator.isProgressRunning('n1'), isFalse);
      });
    });
  });

  group('interactions', () {
    const options = [
      NotificationOption(
        actionId: 'open',
        label: 'Open',
        actionType: OptionActionType.openApp,
      ),
      NotificationOption(
        actionId: 'ignore',
        label: 'Ignore',
        actionType: OptionActionType.dismiss,
      ),
      NotificationOption(
        actionId: 'accept',
        label: 'Accept',
        actionType: OptionActionType.custom,
      ),
    ];

    setUp(() async {
      await simulator.start();
      await simulator.send(
        request(type: NotificationType.withOptions, options: options),
      );
    });

    test('logs taps with the payload', () {
      service.emit(
        const NotificationTapped(
          notificationId: 'n1',
          payload: {
            'notificationId': 'n1',
            'additionalInfo': {'order': '42'},
          },
        ),
      );
      expect(history.entries.last.status, NotificationStatus.tapped);
      expect(
        history.entries.last.event,
        Strings.eventTappedWithPayload('{"additionalInfo":{"order":"42"}}'),
      );
    });

    test('logs each action type with its result', () {
      service
        ..emit(
          const NotificationActionPressed(
            notificationId: 'n1',
            actionId: 'open',
          ),
        )
        ..emit(
          const NotificationActionPressed(
            notificationId: 'n1',
            actionId: 'accept',
          ),
        )
        ..emit(
          const NotificationActionPressed(
            notificationId: 'n1',
            actionId: 'ignore',
          ),
        );
      final events = history.entries
          .where((e) => e.status == NotificationStatus.actionPressed)
          .map((e) => e.event)
          .toList();
      expect(events, [
        Strings.eventAction('Open', 'open_app', Strings.actionResultOpenApp),
        Strings.eventAction('Accept', 'custom', Strings.actionResultCustom),
        Strings.eventAction('Ignore', 'dismiss', Strings.actionResultDismiss),
      ]);
      expect(service.cancelled, ['n1'], reason: 'dismiss removes it');
    });

    test('logs inline replies', () {
      service.emit(
        const NotificationReplied(notificationId: 'n1', text: 'On my way'),
      );
      expect(history.entries.last.status, NotificationStatus.replied);
      expect(history.entries.last.event, Strings.eventReply('On my way'));
    });

    test('handles the interaction that launched the app', () async {
      service.launchInteraction = const NotificationTapped(
        notificationId: 'n1',
        launchedApp: true,
      );
      await simulator.start();
      expect(history.entries.last.event, Strings.eventLaunchedApp);
    });
  });
}
