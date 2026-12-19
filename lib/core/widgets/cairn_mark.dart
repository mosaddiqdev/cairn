import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';

/// The Cairn mark: three stacked stones, the top one in the accent color.
class CairnMark extends StatelessWidget {
  const CairnMark({super.key, this.scale = 1});

  /// 1 is 44 dp wide. The Welcome screen uses a larger mark.
  final double scale;

  Widget _stone(double width, double inset, Color color) {
    return Padding(
      padding: EdgeInsets.only(left: inset * scale),
      child: Container(
        width: width * scale,
        height: 10 * scale,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(5 * scale),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 3 * scale,
        children: [
          _stone(18, 13, CairnColors.accent),
          _stone(30, 7, CairnColors.text),
          _stone(44, 0, CairnColors.text),
        ],
      ),
    );
  }
}
