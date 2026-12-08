import 'dart:async';

import 'package:push_notification_simulator/core/errors.dart';
import 'package:push_notification_simulator/features/notification_form/domain/models/notification_request.dart';
import 'package:push_notification_simulator/services/notification_service.dart';

/// A [NotificationService] that records calls instead of showing
/// notifications. Tests can emit interactions with [emit].
class FakeNotificationService implements NotificationService {
  /// Creates a fake. When [failWith] is set, [show] and [schedule] throw it.
  FakeNotificationService({this.permissionGranted = true, this.failWith});

  /// Value returned by the permission methods.
  bool permissionGranted;

  /// Error thrown by [show] and [schedule], if any.
  NotificationException? failWith;

  /// Warnings returned by [show] and [schedule].
  List<String> warnings = const [];

  /// Requests passed to [show].
  final List<NotificationRequest> shown = [];

  /// Requests passed to [schedule].
  final List<NotificationRequest> scheduled = [];

  /// Progress updates passed to [updateProgress], in order.
  final List<ProgressUpdate> progressUpdates = [];

  /// IDs passed to [cancel].
  final List<String> cancelled = [];

  /// The interaction returned by [getLaunchInteraction].
  NotificationInteraction? launchInteraction;

  final StreamController<NotificationInteraction> _controller =
      StreamController<NotificationInteraction>.broadcast(sync: true);

  /// Emits [interaction] as if the user interacted with a notification.
  void emit(NotificationInteraction interaction) =>
      _controller.add(interaction);

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<bool> isPermissionGranted() async => permissionGranted;

  @override
  Future<bool> openSettings() async => true;

  @override
  Stream<NotificationInteraction> get interactions => _controller.stream;

  @override
  Future<NotificationInteraction?> getLaunchInteraction() async =>
      launchInteraction;

  @override
  Future<DeliveryReport> show(NotificationRequest request) async {
    if (failWith != null) throw failWith!;
    shown.add(request);
    return DeliveryReport(warnings: warnings);
  }

  @override
  Future<DeliveryReport> schedule(NotificationRequest request) async {
    if (failWith != null) throw failWith!;
    scheduled.add(request);
    return DeliveryReport(warnings: warnings, exact: true);
  }

  @override
  Future<void> updateProgress(
    NotificationRequest request,
    ProgressUpdate update,
  ) async {
    progressUpdates.add(update);
  }

  @override
  Future<void> cancel(String notificationId) async {
    cancelled.add(notificationId);
  }

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> dispose() async {
    await _controller.close();
  }
}
