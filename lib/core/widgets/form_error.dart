import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_tokens.dart';

/// An error under a form: an icon and a sentence. Nothing shows when null.
class FormError extends StatelessWidget {
  const FormError(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = message;
    if (text == null) {
      return const SizedBox.shrink();
    }
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: CairnSpace.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              PhosphorIconsFill.warningCircle,
              size: 16,
              color: CairnColors.danger,
            ),
            const SizedBox(width: CairnSpace.sm),
            Expanded(
              child: Text(
                text,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: CairnColors.danger),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
