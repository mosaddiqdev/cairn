import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_tokens.dart';

/// One person's day as a small cairn: a stone per task. Finished tasks are solid
/// stones at the base, tasks still to do are hollow stones on top.
class CairnStack extends StatelessWidget {
  const CairnStack({
    super.key,
    required this.total,
    required this.filled,
    this.color = CairnColors.accent,
  });

  final int total;
  final int filled;
  final Color color;

  /// More tasks than this still count, but the stack stops growing.
  static const int maxStones = 8;
  static const double _height = 112;
  static const double _gap = 3;
  static const double _bottomWidth = 88;
  static const double _topWidth = 40;
  static const _offsets = [-3.0, 2.0, -2.0, 3.0, 0.0];

  @override
  Widget build(BuildContext context) {
    final count = total.clamp(0, maxStones);
    final solid = filled.clamp(0, count);
    final duration = CairnMotion.resolve(context, CairnMotion.base);
    final stoneHeight = count <= 5
        ? 16.0
        : (_height - (count - 1) * _gap) / count;

    return ExcludeSemantics(
      child: SizedBox(
        height: _height,
        width: _bottomWidth + 12,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: _gap,
          children: [
            for (var i = count - 1; i >= 0; i--)
              Transform.translate(
                offset: Offset(_offsets[i % _offsets.length], 0),
                child: AnimatedContainer(
                  duration: duration,
                  curve: CairnMotion.curve,
                  width: count > 1
                      ? _bottomWidth -
                            i * (_bottomWidth - _topWidth) / (count - 1)
                      : 64,
                  height: stoneHeight,
                  decoration: BoxDecoration(
                    color: i < solid ? color : Colors.transparent,
                    border: Border.all(
                      color: i < solid ? color : CairnColors.outline,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(stoneHeight / 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
