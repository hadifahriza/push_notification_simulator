import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/strings.dart';
import '../features/notification_form/presentation/notification_form_screen.dart';
import '../features/notification_history/presentation/history_screen.dart';
import '../features/notification_preview/presentation/preview_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../services/providers.dart';

/// Provides the index of the selected bottom navigation tab.
final selectedTabProvider = NotifierProvider<SelectedTabController, int>(
  SelectedTabController.new,
);

/// The tabs of the app, in navigation order.
enum AppTab {
  /// The compose form.
  compose,

  /// The live preview.
  preview,

  /// The history and log.
  history,

  /// The settings.
  settings,
}

/// Holds the selected tab.
class SelectedTabController extends Notifier<int> {
  @override
  int build() => AppTab.compose.index;

  /// Selects [tab].
  void select(AppTab tab) => state = tab.index;

  /// Selects the tab at [index].
  void selectIndex(int index) => state = index;
}

/// The navigation shell with a bottom navigation bar.
///
/// Uses an [IndexedStack] so each tab keeps its state (for example the form
/// input and scroll position) while switching. Also refreshes the permission
/// state when the app returns to the foreground.
class AppShell extends ConsumerStatefulWidget {
  /// Creates the shell.
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () =>
          ref.read(notificationPermissionProvider.notifier).refresh(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(selectedTabProvider);
    // Keep the simulator alive so interactions are always recorded.
    ref.watch(notificationSimulatorProvider);
    return Scaffold(
      body: IndexedStack(
        index: index,
        // Each tab has its own messenger so snack bars appear above the
        // tab's own bottom bar (for example the send buttons) instead of
        // covering it.
        children: const [
          ScaffoldMessenger(child: NotificationFormScreen()),
          ScaffoldMessenger(child: PreviewScreen()),
          ScaffoldMessenger(child: HistoryScreen()),
          ScaffoldMessenger(child: SettingsScreen()),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: ref
            .read(selectedTabProvider.notifier)
            .selectIndex,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.edit_notifications_outlined),
            selectedIcon: Icon(Icons.edit_notifications),
            label: Strings.navCompose,
          ),
          NavigationDestination(
            icon: Icon(Icons.preview_outlined),
            selectedIcon: Icon(Icons.preview),
            label: Strings.navPreview,
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: Strings.navHistory,
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: Strings.navSettings,
          ),
        ],
      ),
    );
  }
}
