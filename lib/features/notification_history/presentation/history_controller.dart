import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/providers.dart';
import '../../notification_form/domain/models/notification_request.dart';
import '../data/in_memory_history_repository.dart';
import '../domain/history_interfaces.dart';
import '../domain/history_state.dart';
import '../domain/notification_log_entry.dart';

/// Provides the [HistoryRepository]. Defaults to in-memory storage.
final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => InMemoryHistoryRepository(),
);

/// Provides the history state and its [HistoryController].
final historyControllerProvider =
    NotifierProvider<HistoryController, HistoryState>(HistoryController.new);

/// Provides live progress of running notifications, keyed by notification
/// ID.
final activeProgressProvider =
    NotifierProvider<ActiveProgressController, Map<String, ProgressSnapshot>>(
      ActiveProgressController.new,
    );

/// Holds the notification history and exposes it as [HistoryState].
///
/// Implements [HistoryRecorder] so the notification simulator can write to
/// it without depending on Riverpod.
class HistoryController extends Notifier<HistoryState>
    implements HistoryRecorder {
  late HistoryRepository _repository;

  @override
  HistoryState build() {
    _repository = ref.watch(historyRepositoryProvider);
    return _repository.snapshot();
  }

  @override
  void recordRequest(NotificationRequest request) {
    _repository.addRequest(request);
    state = _repository.snapshot();
  }

  @override
  void recordEntry(NotificationLogEntry entry) {
    _repository.addEntry(entry);
    state = _repository.snapshot();
  }

  /// Cancels running progress notifications and removes all history.
  void clear() {
    ref.read(notificationSimulatorProvider).cancelAllRunning();
    _repository.clear();
    state = _repository.snapshot();
  }
}

/// Tracks the live progress of running notifications.
///
/// Implements [ProgressTracker] so the notification simulator can report
/// progress without depending on Riverpod.
class ActiveProgressController extends Notifier<Map<String, ProgressSnapshot>>
    implements ProgressTracker {
  @override
  Map<String, ProgressSnapshot> build() => const {};

  @override
  void update(String notificationId, ProgressSnapshot snapshot) {
    state = {...state, notificationId: snapshot};
  }

  @override
  void remove(String notificationId) {
    if (!state.containsKey(notificationId)) return;
    state = {...state}..remove(notificationId);
  }
}
