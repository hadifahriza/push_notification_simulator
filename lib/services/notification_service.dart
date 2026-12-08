import 'package:flutter/foundation.dart';

import '../features/notification_form/domain/models/notification_request.dart';

/// A user interaction with a notification, reported by a
/// [NotificationService].
@immutable
sealed class NotificationInteraction {
  const NotificationInteraction({
    required this.notificationId,
    this.payload = const <String, dynamic>{},
    this.launchedApp = false,
  });

  /// Identifier of the notification (the request UUID).
  final String notificationId;

  /// Decoded payload of the notification.
  final Map<String, dynamic> payload;

  /// Whether this interaction launched the app from a terminated state.
  final bool launchedApp;
}

/// The notification body was tapped.
final class NotificationTapped extends NotificationInteraction {
  /// Creates a tap interaction.
  const NotificationTapped({
    required super.notificationId,
    super.payload,
    super.launchedApp,
  });
}

/// An action button was pressed.
final class NotificationActionPressed extends NotificationInteraction {
  /// Creates an action interaction for [actionId].
  const NotificationActionPressed({
    required super.notificationId,
    required this.actionId,
    super.payload,
    super.launchedApp,
  });

  /// Identifier of the pressed action.
  final String actionId;
}

/// An inline reply was sent.
final class NotificationReplied extends NotificationInteraction {
  /// Creates a reply interaction with the typed [text].
  const NotificationReplied({
    required super.notificationId,
    required this.text,
    super.payload,
    super.launchedApp,
  });

  /// The reply text. May be empty.
  final String text;
}

/// The cancel action of a running progress notification was pressed.
final class ProgressCancelRequested extends NotificationInteraction {
  /// Creates a cancel request.
  const ProgressCancelRequested({
    required super.notificationId,
    super.payload,
    super.launchedApp,
  });
}

/// The phase of a progress notification update.
enum ProgressPhase {
  /// Progress is running.
  running,

  /// Progress reached 100%.
  completed,

  /// Progress was cancelled.
  cancelled,
}

/// One update of a progress notification.
@immutable
class ProgressUpdate {
  /// Creates an update with [percent] (0 to 100) in [phase].
  ///
  /// [isFirst] is `true` for the first update, so implementations can alert
  /// the user only once.
  const ProgressUpdate({
    required this.percent,
    required this.phase,
    this.isFirst = false,
  });

  /// Progress from 0 to 100.
  final int percent;

  /// The phase of the progress.
  final ProgressPhase phase;

  /// Whether this is the first update.
  final bool isFirst;

  @override
  bool operator ==(Object other) =>
      other is ProgressUpdate &&
      other.percent == percent &&
      other.phase == phase &&
      other.isFirst == isFirst;

  @override
  int get hashCode => Object.hash(percent, phase, isFirst);

  @override
  String toString() => 'ProgressUpdate($percent%, ${phase.name})';
}

/// The outcome of showing or scheduling a notification.
@immutable
class DeliveryReport {
  /// Creates a report with optional [warnings] and, for scheduled
  /// notifications, whether the schedule is [exact].
  const DeliveryReport({this.warnings = const <String>[], this.exact});

  /// Non-fatal problems, for example an image that could not be loaded.
  final List<String> warnings;

  /// For scheduled notifications, whether delivery time is exact. `null`
  /// for immediate notifications.
  final bool? exact;
}

/// The notification engine used by the simulator.
///
/// The app depends only on this interface, so the engine can be replaced
/// (for example with Firebase Cloud Messaging) or mocked in tests.
/// Notification identifiers are the request UUIDs. Implementations map them
/// to platform identifiers.
abstract interface class NotificationService {
  /// Prepares the engine. Must be called once before any other method.
  Future<void> initialize();

  /// Asks the user for permission to show notifications.
  ///
  /// Returns `true` when notifications are allowed afterwards.
  Future<bool> requestPermission();

  /// Returns `true` when notifications are currently allowed.
  Future<bool> isPermissionGranted();

  /// Opens the system notification settings of the app.
  ///
  /// Returns `true` when the settings screen could be opened.
  Future<bool> openSettings();

  /// A broadcast stream of user interactions with notifications.
  Stream<NotificationInteraction> get interactions;

  /// Returns the interaction that launched the app from a terminated
  /// state, or `null` when the app was not launched by a notification.
  Future<NotificationInteraction?> getLaunchInteraction();

  /// Shows [request] immediately.
  ///
  /// Returns a report with non-fatal warnings. Throws a
  /// `NotificationException` when the notification could not be shown.
  Future<DeliveryReport> show(NotificationRequest request);

  /// Schedules [request] for its `scheduledAt` time.
  ///
  /// Returns a report that says whether the schedule is exact. Throws a
  /// `NotificationException` when scheduling failed.
  Future<DeliveryReport> schedule(NotificationRequest request);

  /// Shows or replaces the progress notification of [request] with
  /// [update].
  Future<void> updateProgress(
    NotificationRequest request,
    ProgressUpdate update,
  );

  /// Removes the notification with [notificationId] (and its group
  /// members) from the device, or cancels it if it is still scheduled.
  Future<void> cancel(String notificationId);

  /// Removes all notifications created by the app.
  Future<void> cancelAll();

  /// Releases resources. The service cannot be used afterwards.
  Future<void> dispose();
}
