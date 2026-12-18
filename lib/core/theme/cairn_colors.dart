import 'package:material_ui/material_ui.dart';

/// Color tokens. The values and their rules are in docs/DESIGN.md.
abstract final class CairnColors {
  // Neutrals
  static const canvas = Color(0xFF131415);
  static const surface = Color(0xFF1A1B1D);
  static const raised = Color(0xFF212224);
  static const overlay = Color(0xFF28292C);
  static const borderSubtle = Color(0xFF2A2B2E);
  static const border = Color(0xFF36373B);
  static const outline = Color(0xFF4A4C52);
  static const text = Color(0xFFE8E9EB);
  static const textMuted = Color(0xFF9A9CA2);
  static const textFaint = Color(0xFF65676D);

  // Accent: marks "you". Used sparingly.
  static const accent = Color(0xFF7C9AE6);
  static const accentMuted = Color(0x297C9AE6);
  static const onAccent = Color(0xFF0F1012);

  // Semantic: status only.
  static const success = Color(0xFF4FBF8B);
  static const successMuted = Color(0x244FBF8B);
  static const warning = Color(0xFFE0A54A);
  static const warningMuted = Color(0x24E0A54A);
  static const danger = Color(0xFFEF5B5B);
  static const dangerMuted = Color(0x24EF5B5B);
}
