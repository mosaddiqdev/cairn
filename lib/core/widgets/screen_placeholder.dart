import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_tokens.dart';
import 'screen_title.dart';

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
            ScreenTitle(title),
            const SizedBox(height: CairnSpace.sm),
            Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: CairnColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
