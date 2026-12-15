import 'package:material_ui/material_ui.dart';

import 'cairn_colors.dart';
import 'cairn_tokens.dart';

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
    fontFamily: 'Inter',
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
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: CairnColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 64,
      indicatorColor: CairnColors.accentMuted,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 24,
          color: states.contains(WidgetState.selected)
              ? CairnColors.accent
              : CairnColors.textMuted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? CairnColors.text
              : CairnColors.textMuted,
        ),
      ),
    ),
  );
}

OutlineInputBorder _outline(Color color, {double width = 1}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(CairnRadius.control),
    borderSide: BorderSide(color: color, width: width),
  );
}

/// The type scale from docs/DESIGN.md: 12, 13, 14, 16, 20, 28 sp.
TextTheme _buildTextTheme() {
  const base = TextStyle(
    fontFamily: 'Inter',
    color: CairnColors.text,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  return TextTheme(
    headlineMedium: base.copyWith(
      fontSize: 28,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.6,
      height: 1.2,
    ),
    titleLarge: base.copyWith(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.3,
      height: 1.3,
    ),
    titleMedium: base.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.3,
    ),
    bodyLarge: base.copyWith(fontSize: 16),
    bodyMedium: base.copyWith(fontSize: 14),
    bodySmall: base.copyWith(fontSize: 13, color: CairnColors.textMuted),
    labelLarge: base.copyWith(fontSize: 14, fontWeight: FontWeight.w500),
    labelMedium: base.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: CairnColors.textMuted,
    ),
    labelSmall: base.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: CairnColors.textMuted,
    ),
  );
}
