import 'package:material_ui/material_ui.dart';

import 'cairn_colors.dart';

/// Typography. Instrument Serif is used for screen titles only; everything
/// else is Instrument Sans.
abstract final class CairnType {
  static const sansFamily = 'InstrumentSans';
  static const serifFamily = 'InstrumentSerif';

  /// Instrument Sans is a variable font, so the weight axis is set explicitly.
  static TextStyle sans(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = CairnColors.text,
    double height = 1.4,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: sansFamily,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle serif(
    double size, {
    Color color = CairnColors.text,
    double height = 1.1,
  }) {
    return TextStyle(
      fontFamily: serifFamily,
      fontSize: size,
      fontWeight: FontWeight.w400,
      color: color,
      height: height,
    );
  }
}
