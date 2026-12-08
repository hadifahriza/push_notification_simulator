import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/app_settings.dart';

/// Provides the [AppSettings] and its [SettingsController].
final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

/// Holds the user preferences for the lifetime of the app.
class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => const AppSettings();

  /// Switches the app to [mode].
  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
  }
}
