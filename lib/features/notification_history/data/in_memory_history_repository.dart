import '../../notification_form/domain/models/notification_request.dart';
import '../domain/history_interfaces.dart';
import '../domain/history_state.dart';
import '../domain/notification_log_entry.dart';

/// A [HistoryRepository] that keeps history in memory for the lifetime of
/// the app process.
class InMemoryHistoryRepository implements HistoryRepository {
  final List<NotificationRequest> _requests = [];
  final Map<String, List<NotificationLogEntry>> _entries = {};

  @override
  void addRequest(NotificationRequest request) {
    if (_entries.containsKey(request.id)) return;
    _requests.add(request);
    _entries[request.id] = [];
  }

  @override
  void addEntry(NotificationLogEntry entry) {
    _entries[entry.notificationId]?.add(entry);
  }

  @override
  void clear() {
    _requests.clear();
    _entries.clear();
  }

  @override
  HistoryState snapshot() {
    return HistoryState(
      records: List.unmodifiable([
        for (final request in _requests.reversed)
          HistoryRecord(
            request: request,
            entries: List.unmodifiable(_entries[request.id] ?? const []),
          ),
      ]),
    );
  }
}
