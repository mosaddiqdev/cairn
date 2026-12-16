import 'package:material_ui/material_ui.dart';

/// Spacing on a 4 pt grid.
abstract final class CairnSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Corner radii. Avatars are the only fully round shape.
abstract final class CairnRadius {
  static const double control = 6;
  static const double container = 10;
}

/// Motion answers an action. Nothing loops, bounces or pulses.
abstract final class CairnMotion {
  /// Small feedback, such as a pressed tab.
  static const fast = Duration(milliseconds: 120);

  /// Indicators and icon swaps.
  static const base = Duration(milliseconds: 180);

  /// Changing tab: the old screen fades out, then the new one fades in.
  static const page = Duration(milliseconds: 260);

  static const curve = Curves.easeOutCubic;

  /// Zero when the system asks to remove animations.
  static Duration resolve(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}
