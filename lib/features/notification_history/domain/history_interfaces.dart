import 'package:flutter/foundation.dart';

import '../../notification_form/domain/models/notification_request.dart';
import 'history_state.dart';
import 'notification_log_entry.dart';

/// Storage for sent notifications and their events.
///
/// The default implementation keeps everything in memory. Implement this
/// interface to persist history (for example with a local database).
abstract interface class HistoryRepository {
  /// Adds [request] as a new record. Does nothing if it already exists.
  void addRequest(NotificationRequest request);

  /// Appends [entry] to the record of its notification.
  ///
  /// Entries for unknown notifications are ignored.
  void addEntry(NotificationLogEntry entry);

  /// Removes all records and entries.
  void clear();

  /// Returns an immutable snapshot of the current history, newest first.
  HistoryState snapshot();
}

/// Receives history events from the notification simulator.
///
/// Decouples the simulator from the presentation layer.
abstract interface class HistoryRecorder {
  /// Records that [request] was submitted.
  void recordRequest(NotificationRequest request);

  /// Records an event for an existing notification.
  void recordEntry(NotificationLogEntry entry);
}

/// The live state of a running progress notification.
@immutable
class ProgressSnapshot {
  /// Creates a snapshot with [percent] (0 to 100) and whether the progress
  /// is [indeterminate].
  const ProgressSnapshot({required this.percent, required this.indeterminate});

  /// Progress from 0 to 100.
  final int percent;

  /// Whether the percentage is hidden.
  final bool indeterminate;

  @override
  bool operator ==(Object other) =>
      other is ProgressSnapshot &&
      other.percent == percent &&
      other.indeterminate == indeterminate;

  @override
  int get hashCode => Object.hash(percent, indeterminate);
}

/// Receives live progress updates from the notification simulator.
abstract interface class ProgressTracker {
  /// Reports the current [snapshot] of the notification with
  /// [notificationId].
  void update(String notificationId, ProgressSnapshot snapshot);

  /// Reports that the progress of [notificationId] ended (completed or
  /// cancelled).
  void remove(String notificationId);
}
