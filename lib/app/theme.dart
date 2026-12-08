import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Light and dark Material 3 themes of the app.
abstract final class AppTheme {
  /// The light theme.
  static ThemeData get light => _build(
    AppColors.lightScheme,
    scaffoldBackground: AppColors.lightBackground,
  );

  /// The dark theme.
  static ThemeData get dark =>
      _build(AppColors.darkScheme, scaffoldBackground: AppColors.background);

  static ThemeData _build(ColorScheme scheme, {Color? scaffoldBackground}) {
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      scaffoldBackgroundColor: scaffoldBackground ?? scheme.surface,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        isDense: true,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        margin: EdgeInsets.zero,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
