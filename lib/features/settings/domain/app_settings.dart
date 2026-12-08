import 'package:material_ui/material_ui.dart';

/// User preferences of the app.
@immutable
class AppSettings {
  /// Creates settings with a [themeMode].
  const AppSettings({this.themeMode = ThemeMode.system});

  /// Light, dark, or follow the system.
  final ThemeMode themeMode;

  /// Returns a copy with the given fields replaced.
  AppSettings copyWith({ThemeMode? themeMode}) =>
      AppSettings(themeMode: themeMode ?? this.themeMode);

  @override
  bool operator ==(Object other) =>
      other is AppSettings && other.themeMode == themeMode;

  @override
  int get hashCode => themeMode.hashCode;
}
