import 'package:flutter_test/flutter_test.dart';
import 'package:push_notification_simulator/features/notification_form/domain/models/notification_enums.dart';
import 'package:push_notification_simulator/features/notification_form/domain/models/notification_request.dart';
import 'package:push_notification_simulator/features/notification_history/data/in_memory_history_repository.dart';
import 'package:push_notification_simulator/features/notification_history/domain/notification_log_entry.dart';

NotificationRequest _request(String id) => NotificationRequest(
  id: id,
  type: NotificationType.normal,
  title: 'Title $id',
  body: 'Body',
  createdAt: DateTime(2026),
);

NotificationLogEntry _entry(String notificationId, NotificationStatus status) =>
    NotificationLogEntry(
      id: '$notificationId-${status.name}',
      notificationId: notificationId,
      status: status,
      event: status.label,
      timestamp: DateTime(2026),
    );

void main() {
  test('keeps records newest first with their entries in order', () {
    final repository = InMemoryHistoryRepository()
      ..addRequest(_request('a'))
      ..addRequest(_request('b'))
      ..addEntry(_entry('a', NotificationStatus.sent))
      ..addEntry(_entry('a', NotificationStatus.tapped));

    final state = repository.snapshot();
    expect(state.records.map((r) => r.request.id), ['b', 'a']);
    expect(state.recordFor('a')!.entries.map((e) => e.status), [
      NotificationStatus.sent,
      NotificationStatus.tapped,
    ]);
    expect(state.recordFor('a')!.latestStatus, NotificationStatus.tapped);
    expect(state.recordFor('b')!.latestStatus, isNull);
  });

  test('ignores duplicates and entries for unknown notifications', () {
    final repository = InMemoryHistoryRepository()
      ..addRequest(_request('a'))
      ..addRequest(_request('a'))
      ..addEntry(_entry('missing', NotificationStatus.sent));
    expect(repository.snapshot().records, hasLength(1));
  });

  test('snapshots are immutable and clear empties the history', () {
    final repository = InMemoryHistoryRepository()..addRequest(_request('a'));
    final snapshot = repository.snapshot();
    expect(
      () => snapshot.records.add(snapshot.records.first),
      throwsUnsupportedError,
    );
    repository.clear();
    expect(repository.snapshot().isEmpty, isTrue);
    expect(snapshot.records, hasLength(1), reason: 'old snapshot unchanged');
  });
}
