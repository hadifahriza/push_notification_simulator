import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/notification_history/presentation/history_controller.dart';
import 'notification_service.dart';
import 'notification_simulator.dart';

/// Provides the [NotificationService].
///
/// Must be overridden with an initialized implementation, which
/// `bootstrap()` does. Tests override it with a fake.
final notificationServiceProvider = Provider<NotificationService>(
  (ref) => throw UnimplementedError(
    'notificationServiceProvider must be overridden in bootstrap().',
  ),
);

/// Provides the [NotificationSimulator], wired to the history and progress
/// controllers. It starts listening for interactions when first read.
final notificationSimulatorProvider = Provider<NotificationSimulator>((ref) {
  final simulator = NotificationSimulator(
    service: ref.watch(notificationServiceProvider),
    history: ref.read(historyControllerProvider.notifier),
    progress: ref.read(activeProgressProvider.notifier),
  );
  unawaited(simulator.start());
  ref.onDispose(simulator.dispose);
  return simulator;
});

/// Provides whether notifications are allowed, with methods to ask again.
final notificationPermissionProvider =
    AsyncNotifierProvider<NotificationPermissionController, bool>(
      NotificationPermissionController.new,
    );

/// Tracks the notification permission.
class NotificationPermissionController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() =>
      ref.watch(notificationServiceProvider).isPermissionGranted();

  /// Asks the user for permission. Returns `true` when it is granted.
  Future<bool> request() async {
    final granted = await ref
        .read(notificationServiceProvider)
        .requestPermission();
    state = AsyncData(granted);
    return granted;
  }

  /// Opens the system notification settings of the app.
  Future<void> openSettings() async {
    await ref.read(notificationServiceProvider).openSettings();
  }

  /// Re-reads the permission, for example after returning from settings.
  Future<void> refresh() async {
    final granted = await ref
        .read(notificationServiceProvider)
        .isPermissionGranted();
    state = AsyncData(granted);
  }
}
