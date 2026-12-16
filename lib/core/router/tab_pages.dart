import 'package:material_ui/material_ui.dart';

import '../theme/cairn_tokens.dart';

/// Keeps every tab alive and moves between them with a short cross-fade and a
/// small sideways slide, toward the side the new tab is on.
class TabPages extends StatelessWidget {
  const TabPages({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < children.length; i++)
          _TabPage(
            active: i == currentIndex,
            hiddenSign: (i - currentIndex).sign,
            child: children[i],
          ),
      ],
    );
  }
}

class _TabPage extends StatefulWidget {
  const _TabPage({
    required this.active,
    required this.hiddenSign,
    required this.child,
  });

  final bool active;

  /// -1 when the tab sits left of the current one, 1 when right, 0 when current.
  final int hiddenSign;
  final Widget child;

  @override
  State<_TabPage> createState() => _TabPageState();
}

class _TabPageState extends State<_TabPage>
    with SingleTickerProviderStateMixin {
  static const double _shift = 0.04;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: CairnMotion.base,
    value: widget.active ? 1 : 0,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: CairnMotion.curve,
  );

  // The side this tab hides on. Only updated while it is hidden or leaving, so
  // an entering tab still slides in from the side it was waiting on.
  late int _sign = widget.hiddenSign;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = CairnMotion.resolve(context, CairnMotion.base);
  }

  @override
  void didUpdateWidget(_TabPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.active) {
      _sign = widget.hiddenSign;
    }
    if (widget.active != oldWidget.active) {
      if (widget.active) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => Offstage(
        offstage: _controller.isDismissed,
        child: TickerMode(
          enabled: !_controller.isDismissed,
          child: IgnorePointer(
            ignoring: !widget.active,
            child: FadeTransition(
              opacity: _curve,
              child: SlideTransition(
                position: _curve.drive(
                  Tween<Offset>(
                    begin: Offset(_sign * _shift, 0),
                    end: Offset.zero,
                  ),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
