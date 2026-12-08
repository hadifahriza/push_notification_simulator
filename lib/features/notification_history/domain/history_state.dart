import 'package:flutter/foundation.dart';

import '../../notification_form/domain/models/notification_request.dart';
import 'notification_log_entry.dart';

/// A sent notification together with its events.
@immutable
class HistoryRecord {
  /// Creates a record for [request] with its [entries] in chronological
  /// order.
  const HistoryRecord({required this.request, required this.entries});

  /// The notification that was sent.
  final NotificationRequest request;

  /// Events in chronological order (oldest first).
  final List<NotificationLogEntry> entries;

  /// The status of the most recent event, or `null` when there is none.
  NotificationStatus? get latestStatus =>
      entries.isEmpty ? null : entries.last.status;

  /// The time of the most recent event, or the creation time.
  DateTime get lastActivity =>
      entries.isEmpty ? request.createdAt : entries.last.timestamp;

  /// Returns a copy with the given fields replaced.
  HistoryRecord copyWith({
    NotificationRequest? request,
    List<NotificationLogEntry>? entries,
  }) {
    return HistoryRecord(
      request: request ?? this.request,
      entries: entries ?? this.entries,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HistoryRecord &&
      other.request == request &&
      listEquals(other.entries, entries);

  @override
  int get hashCode => Object.hash(request, Object.hashAll(entries));
}

/// The full history shown on the history screen.
@immutable
class HistoryState {
  /// Creates a state with [records], newest first.
  const HistoryState({this.records = const <HistoryRecord>[]});

  /// Records, newest first.
  final List<HistoryRecord> records;

  /// Whether there are no records.
  bool get isEmpty => records.isEmpty;

  /// Returns the record of the notification with [notificationId], or
  /// `null` when it is not in the history.
  HistoryRecord? recordFor(String notificationId) {
    for (final record in records) {
      if (record.request.id == notificationId) return record;
    }
    return null;
  }

  /// Returns a copy with the given fields replaced.
  HistoryState copyWith({List<HistoryRecord>? records}) =>
      HistoryState(records: records ?? this.records);

  @override
  bool operator ==(Object other) =>
      other is HistoryState && listEquals(other.records, records);

  @override
  int get hashCode => Object.hashAll(records);
}
