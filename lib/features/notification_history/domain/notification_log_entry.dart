import 'package:flutter/foundation.dart';

import '../../../core/strings.dart';

/// The status a log entry reports for a notification.
enum NotificationStatus {
  /// Waiting for a future delivery time.
  scheduled(Strings.statusScheduled),

  /// Shown on the device.
  sent(Strings.statusSent),

  /// A progress notification is running.
  inProgress(Strings.statusInProgress),

  /// The notification body was tapped.
  tapped(Strings.statusTapped),

  /// An action button was pressed.
  actionPressed(Strings.statusActionPressed),

  /// An inline reply was sent.
  replied(Strings.statusReplied),

  /// A progress notification reached 100%.
  completed(Strings.statusCompleted),

  /// A progress notification was cancelled.
  cancelled(Strings.statusCancelled),

  /// Something went wrong, but the notification may still have been shown.
  warning(Strings.statusWarning),

  /// Sending failed.
  failed(Strings.statusFailed);

  const NotificationStatus(this.label);

  /// Display name for the UI.
  final String label;
}

/// One timestamped event in the life of a notification.
@immutable
class NotificationLogEntry {
  /// Creates a log entry.
  ///
  /// [notificationId] links the entry to a `NotificationRequest`. [event]
  /// is a human-readable description.
  const NotificationLogEntry({
    required this.id,
    required this.notificationId,
    required this.status,
    required this.event,
    required this.timestamp,
  });

  /// Unique identifier of the entry.
  final String id;

  /// Identifier of the notification this entry belongs to.
  final String notificationId;

  /// Status reported by this event.
  final NotificationStatus status;

  /// Human-readable description of the event.
  final String event;

  /// When the event happened.
  final DateTime timestamp;

  /// Returns a copy with the given fields replaced.
  NotificationLogEntry copyWith({
    String? id,
    String? notificationId,
    NotificationStatus? status,
    String? event,
    DateTime? timestamp,
  }) {
    return NotificationLogEntry(
      id: id ?? this.id,
      notificationId: notificationId ?? this.notificationId,
      status: status ?? this.status,
      event: event ?? this.event,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationLogEntry &&
      other.id == id &&
      other.notificationId == notificationId &&
      other.status == status &&
      other.event == event &&
      other.timestamp == timestamp;

  @override
  int get hashCode => Object.hash(id, notificationId, status, event, timestamp);

  @override
  String toString() =>
      'NotificationLogEntry($notificationId, ${status.name}, "$event")';
}
