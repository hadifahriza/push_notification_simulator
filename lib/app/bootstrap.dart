import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/local_notification_service.dart';
import '../services/notification_service.dart';
import '../services/providers.dart';
import 'app.dart';

/// Initializes services and starts the app.
///
/// Creates and initializes the [NotificationService] before the first
/// frame, makes it available through [notificationServiceProvider], starts
/// the notification simulator and asks for notification permission.
/// Pass a custom [service] to run the app with another engine.
Future<void> bootstrap({NotificationService? service}) async {
  WidgetsFlutterBinding.ensureInitialized();

  final notificationService = service ?? LocalNotificationService();
  await notificationService.initialize();

  final container = ProviderContainer(
    overrides: [
      notificationServiceProvider.overrideWithValue(notificationService),
    ],
  );
  // Start listening for interactions (including the one that launched the
  // app) before the UI is built.
  container.read(notificationSimulatorProvider);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const PushNotificationSimulatorApp(),
    ),
  );

  await container.read(notificationPermissionProvider.notifier).request();
}
