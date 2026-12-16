import 'package:material_ui/material_ui.dart';

import '../theme/cairn_tokens.dart';

/// Keeps every tab alive and changes between them with a Material "fade
/// through": the old tab fades out first, then the new tab fades in while it
/// grows slightly. There is no sideways slide, because sliding suggests the tabs
/// can be swiped between.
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
          _TabPage(active: i == currentIndex, child: children[i]),
      ],
    );
  }
}

class _TabPage extends StatefulWidget {
  const _TabPage({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<_TabPage> createState() => _TabPageState();
}

class _TabPageState extends State<_TabPage>
    with SingleTickerProviderStateMixin {
  /// Share of the transition spent on the outgoing fade (about 90 ms of 260).
  static const double _enterAt = 0.35;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: CairnMotion.page,
    value: widget.active ? 1 : 0,
  );

  // Entering: wait for the old tab to leave, then fade in with ease-out.
  // Leaving: fade out during the first part, accelerating.
  late final CurvedAnimation _opacity = CurvedAnimation(
    parent: _controller,
    curve: const Interval(_enterAt, 1, curve: Curves.easeOutCubic),
    reverseCurve: Interval(1 - _enterAt, 1, curve: Curves.easeIn.flipped),
  );

  // Only the entering tab scales. The leaving tab stays at full size.
  late final CurvedAnimation _scaleCurve = CurvedAnimation(
    parent: _controller,
    curve: const Interval(_enterAt, 1, curve: Curves.easeOutCubic),
    reverseCurve: const Threshold(0),
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 0.97,
    end: 1,
  ).animate(_scaleCurve);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = CairnMotion.resolve(context, CairnMotion.page);
  }

  @override
  void didUpdateWidget(_TabPage oldWidget) {
    super.didUpdateWidget(oldWidget);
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
    _opacity.dispose();
    _scaleCurve.dispose();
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
              opacity: _opacity,
              child: ScaleTransition(scale: _scale, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
