import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants.dart';
import '../../../core/strings.dart';
import '../../../services/providers.dart';
import '../../notification_history/presentation/history_controller.dart';
import '../../notification_history/presentation/history_screen.dart';
import 'settings_controller.dart';

/// Theme, history reset, permission status and version information.
class SettingsScreen extends ConsumerWidget {
  /// Creates the screen.
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final historyEmpty = ref.watch(
      historyControllerProvider.select((state) => state.isEmpty),
    );
    final permission = ref.watch(notificationPermissionProvider).value;
    final theme = Theme.of(context);

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text(Strings.settingsTitle)),
      body: ListView(
        children: [
          header(Strings.settingsAppearance),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              key: const ValueKey('theme_selector'),
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto),
                  label: Text(Strings.themeSystem),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_outlined),
                  label: Text(Strings.themeLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_outlined),
                  label: Text(Strings.themeDark),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (selection) => ref
                  .read(settingsControllerProvider.notifier)
                  .setThemeMode(selection.first),
            ),
          ),
          header(Strings.settingsData),
          ListTile(
            key: const ValueKey('tile_reset_history'),
            leading: const Icon(Icons.delete_sweep_outlined),
            title: const Text(Strings.settingsResetHistory),
            subtitle: const Text(Strings.settingsResetHistorySubtitle),
            enabled: !historyEmpty,
            onTap: () => confirmAndClearHistory(context, ref),
          ),
          ListTile(
            leading: Icon(
              permission == true
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
            ),
            title: const Text(Strings.settingsPermission),
            subtitle: Text(
              permission == true
                  ? Strings.settingsPermissionGranted
                  : Strings.settingsPermissionDenied,
            ),
            onTap: () async {
              final notifier = ref.read(
                notificationPermissionProvider.notifier,
              );
              final granted = await notifier.request();
              if (!granted) await notifier.openSettings();
            },
          ),
          header(Strings.settingsAbout),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text(Strings.appName),
            subtitle: Text(Strings.settingsAboutDescription),
          ),
          const ListTile(
            key: ValueKey('tile_version'),
            leading: Icon(Icons.tag),
            title: Text(Strings.settingsVersion),
            subtitle: Text(AppConstants.appVersion),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text(Strings.settingsLicenses),
            onTap: () => showLicensePage(
              context: context,
              applicationName: Strings.appName,
              applicationVersion: AppConstants.appVersion,
            ),
          ),
        ],
      ),
    );
  }
}
