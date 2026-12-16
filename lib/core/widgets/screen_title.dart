import 'package:material_ui/material_ui.dart';

/// A screen title in the serif face. Marked as a heading for screen readers.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.headlineMedium),
    );
  }
}
