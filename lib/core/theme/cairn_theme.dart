import 'package:material_ui/material_ui.dart';

import 'cairn_colors.dart';
import 'cairn_tokens.dart';
import 'cairn_type.dart';

/// The single Cairn theme: dark, charcoal, built from explicit tokens.
final ThemeData cairnTheme = _buildTheme();

ThemeData _buildTheme() {
  const scheme = ColorScheme.dark(
    primary: CairnColors.text,
    onPrimary: CairnColors.canvas,
    secondary: CairnColors.accent,
    onSecondary: CairnColors.onAccent,
    error: CairnColors.danger,
    onError: CairnColors.canvas,
    surface: CairnColors.canvas,
    onSurface: CairnColors.text,
    onSurfaceVariant: CairnColors.textMuted,
    outline: CairnColors.border,
    outlineVariant: CairnColors.borderSubtle,
    surfaceContainerLowest: CairnColors.canvas,
    surfaceContainerLow: CairnColors.surface,
    surfaceContainer: CairnColors.surface,
    surfaceContainerHigh: CairnColors.raised,
    surfaceContainerHighest: CairnColors.overlay,
  );

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: CairnColors.canvas,
    fontFamily: CairnType.sansFamily,
    textTheme: _buildTextTheme(),
    splashFactory: NoSplash.splashFactory,
    highlightColor: CairnColors.raised,
    dividerTheme: const DividerThemeData(
      color: CairnColors.borderSubtle,
      thickness: 1,
      space: 1,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: CairnColors.accent,
      selectionColor: CairnColors.accentMuted,
      selectionHandleColor: CairnColors.accent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: CairnColors.raised,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: CairnSpace.lg,
        vertical: CairnSpace.md,
      ),
      hintStyle: const TextStyle(color: CairnColors.textFaint),
      errorStyle: const TextStyle(color: CairnColors.danger, fontSize: 12),
      border: _outline(CairnColors.border),
      enabledBorder: _outline(CairnColors.border),
      focusedBorder: _outline(CairnColors.accent, width: 1.5),
      errorBorder: _outline(CairnColors.danger),
      focusedErrorBorder: _outline(CairnColors.danger, width: 1.5),
    ),
  );
}

OutlineInputBorder _outline(Color color, {double width = 1}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(CairnRadius.control),
    borderSide: BorderSide(color: color, width: width),
  );
}

/// The type scale from docs/DESIGN.md: 12, 13, 14, 16, 20, 32.
TextTheme _buildTextTheme() {
  return TextTheme(
    headlineMedium: CairnType.serif(32),
    titleLarge: CairnType.sans(
      20,
      weight: FontWeight.w600,
      height: 1.3,
      letterSpacing: -0.2,
    ),
    titleMedium: CairnType.sans(16, weight: FontWeight.w600, height: 1.3),
    bodyLarge: CairnType.sans(16),
    bodyMedium: CairnType.sans(14),
    bodySmall: CairnType.sans(13, color: CairnColors.textMuted),
    labelLarge: CairnType.sans(14, weight: FontWeight.w500),
    labelMedium: CairnType.sans(
      13,
      weight: FontWeight.w500,
      color: CairnColors.textMuted,
    ),
    labelSmall: CairnType.sans(
      12,
      weight: FontWeight.w500,
      color: CairnColors.textMuted,
    ),
  );
}
