import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_tokens.dart';

/// A titled screen with one line of text. Used until each screen is built.
class ScreenPlaceholder extends StatelessWidget {
  const ScreenPlaceholder({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          CairnSpace.lg,
          CairnSpace.xl,
          CairnSpace.lg,
          CairnSpace.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: textTheme.headlineMedium),
            ),
            const SizedBox(height: CairnSpace.sm),
            Text(
              message,
              style: textTheme.bodyMedium?.copyWith(
                color: CairnColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
