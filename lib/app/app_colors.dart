import 'package:material_ui/material_ui.dart';

/// The app's brand palette and the dark [ColorScheme] built from it.
abstract final class AppColors {
  /// Brand primary (blue).
  static const Color primary = Color(0xFF60A5FA);

  /// Brand secondary (green).
  static const Color secondary = Color(0xFF34D399);

  /// Brand tertiary (yellow).
  static const Color tertiary = Color(0xFFFACC15);

  /// Error (red).
  static const Color error = Color(0xFFF87171);

  /// Page background, behind every surface.
  static const Color background = Color(0xFF0B1224);

  /// Default surface of cards, sheets and bars.
  static const Color surface = Color(0xFF111C35);

  /// Most raised surface tone.
  static const Color surfaceVariant = Color(0xFF263858);

  /// The dark color scheme of the app.
  ///
  /// Surface container tones are stepped between [background] and
  /// [surfaceVariant] so raised elements stay visible on [surface].
  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: primary,
    onPrimary: Color(0xFF082F63),
    primaryContainer: Color(0xFF1E40AF),
    onPrimaryContainer: Color(0xFFDBEAFE),
    secondary: secondary,
    onSecondary: Color(0xFF064E3B),
    secondaryContainer: Color(0xFF065F46),
    onSecondaryContainer: Color(0xFFD1FAE5),
    tertiary: tertiary,
    onTertiary: Color(0xFF422006),
    tertiaryContainer: Color(0xFF78350F),
    onTertiaryContainer: Color(0xFFFEF3C7),
    error: error,
    onError: Color(0xFF450A0A),
    errorContainer: Color(0xFF7F1D1D),
    onErrorContainer: Color(0xFFFEE2E2),
    surface: surface,
    onSurface: Color(0xFFF8FAFC),
    onSurfaceVariant: Color(0xFFA5B4CC),
    surfaceDim: background,
    surfaceBright: Color(0xFF2E4266),
    surfaceContainerLowest: background,
    surfaceContainerLow: Color(0xFF0E1830),
    surfaceContainer: Color(0xFF16233F),
    surfaceContainerHigh: Color(0xFF1D2D4C),
    surfaceContainerHighest: surfaceVariant,
    outline: Color(0xFF64748B),
    outlineVariant: Color(0xFF334155),
    inverseSurface: Color(0xFFF8FAFC),
    onInverseSurface: surface,
    inversePrimary: Color(0xFF2563EB),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: primary,
  );

  /// Page background in light mode, behind every surface.
  static const Color lightBackground = Color(0xFFF5F8FF);

  /// The light color scheme of the app.
  ///
  /// Surface container tones are stepped between white and
  /// `0xFFE8EEF8` (the light surface variant).
  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF2563EB),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFDBEAFE),
    onPrimaryContainer: Color(0xFF1E3A8A),
    secondary: Color(0xFF059669),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFD1FAE5),
    onSecondaryContainer: Color(0xFF065F46),
    tertiary: Color(0xFFD97706),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFEF3C7),
    onTertiaryContainer: Color(0xFF78350F),
    error: Color(0xFFDC2626),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFEE2E2),
    onErrorContainer: Color(0xFF991B1B),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF111C35),
    onSurfaceVariant: Color(0xFF475569),
    surfaceDim: Color(0xFFDDE4F0),
    surfaceBright: Color(0xFFFFFFFF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF8FAFF),
    surfaceContainer: Color(0xFFF2F6FC),
    surfaceContainerHigh: Color(0xFFEDF2FA),
    surfaceContainerHighest: Color(0xFFE8EEF8),
    outline: Color(0xFF94A3B8),
    outlineVariant: Color(0xFFCBD5E1),
    inverseSurface: Color(0xFF111C35),
    onInverseSurface: Color(0xFFF8FAFC),
    inversePrimary: Color(0xFF93C5FD),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Color(0xFF2563EB),
  );
}
