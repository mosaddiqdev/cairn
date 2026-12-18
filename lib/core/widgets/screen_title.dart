import 'package:material_ui/material_ui.dart';

import '../theme/cairn_type.dart';

/// A screen title in the large serif face. Marked as a heading for screen readers.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(text, style: CairnType.serif(44, height: 1)),
    );
  }
}
