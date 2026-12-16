import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_tokens.dart';
import '../theme/cairn_type.dart';

class CairnTab {
  const CairnTab({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// The bottom tab bar. A small accent "stone" hangs from the top edge and glides
/// to the selected tab. The selected icon swaps from outline to filled.
class CairnTabBar extends StatelessWidget {
  const CairnTabBar({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onSelected,
  });

  final List<CairnTab> tabs;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  static const double _height = 64;
  static const double _stoneWidth = 20;
  static const double _stoneHeight = 3;

  @override
  Widget build(BuildContext context) {
    final duration = CairnMotion.resolve(context, CairnMotion.base);

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: CairnColors.surface,
        border: Border(top: BorderSide(color: CairnColors.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: _height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cell = constraints.maxWidth / tabs.length;
              return Stack(
                children: [
                  AnimatedPositioned(
                    duration: duration,
                    curve: CairnMotion.curve,
                    top: 0,
                    left: cell * currentIndex + (cell - _stoneWidth) / 2,
                    width: _stoneWidth,
                    height: _stoneHeight,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        color: CairnColors.accent,
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(_stoneHeight),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < tabs.length; i++)
                        Expanded(
                          child: _TabButton(
                            tab: tabs[i],
                            selected: i == currentIndex,
                            onTap: () => onSelected(i),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatefulWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final CairnTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_TabButton> createState() => _TabButtonState();
}

class _TabButtonState extends State<_TabButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  void _handleTap() {
    if (!widget.selected) {
      HapticFeedback.selectionClick();
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final tab = widget.tab;
    final selected = widget.selected;
    final duration = CairnMotion.resolve(context, CairnMotion.fast);
    final color = selected ? CairnColors.text : CairnColors.textMuted;

    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      onTap: widget.onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: _handleTap,
          child: AnimatedScale(
            scale: _pressed ? 0.94 : 1,
            duration: duration,
            curve: CairnMotion.curve,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedSwitcher(
                  duration: duration,
                  switchInCurve: CairnMotion.curve,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(
                        begin: 0.85,
                        end: 1,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: Icon(
                    selected ? tab.activeIcon : tab.icon,
                    key: ValueKey<bool>(selected),
                    size: 24,
                    color: color,
                  ),
                ),
                const SizedBox(height: CairnSpace.xs),
                AnimatedDefaultTextStyle(
                  duration: duration,
                  curve: CairnMotion.curve,
                  style: CairnType.sans(
                    12,
                    weight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: color,
                    height: 1.2,
                  ),
                  child: Text(tab.label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
