import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/strings.dart';
import '../features/settings/presentation/settings_controller.dart';
import 'app_shell.dart';
import 'theme.dart';

/// The root widget: theme and navigation shell.
class PushNotificationSimulatorApp extends ConsumerWidget {
  /// Creates the root widget.
  const PushNotificationSimulatorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(
      settingsControllerProvider.select((settings) => settings.themeMode),
    );
    return MaterialApp(
      title: Strings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: const AppShell(),
    );
  }
}
