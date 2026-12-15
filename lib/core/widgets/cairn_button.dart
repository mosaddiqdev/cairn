import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_tokens.dart';

enum CairnButtonVariant { primary, secondary, ghost, destructive }

/// The app's button. One primary button per screen.
class CairnButton extends StatelessWidget {
  const CairnButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = CairnButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final CairnButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final (Color? background, Color foreground, BorderSide? side) =
        switch (variant) {
          CairnButtonVariant.primary => (
            CairnColors.text,
            CairnColors.canvas,
            null,
          ),
          CairnButtonVariant.secondary => (
            CairnColors.raised,
            CairnColors.text,
            const BorderSide(color: CairnColors.border),
          ),
          CairnButtonVariant.ghost => (null, CairnColors.text, null),
          CairnButtonVariant.destructive => (null, CairnColors.danger, null),
        };

    final style = FilledButton.styleFrom(
      backgroundColor: background,
      foregroundColor: foreground,
      disabledBackgroundColor: loading ? background : CairnColors.raised,
      disabledForegroundColor: loading ? foreground : CairnColors.textFaint,
      side: side,
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: CairnSpace.lg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CairnRadius.control),
      ),
      textStyle: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );

    final content = loading
        ? SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          )
        : _ButtonLabel(label: label, icon: icon);
    final onTap = loading ? null : onPressed;

    final button = switch (variant) {
      CairnButtonVariant.primary ||
      CairnButtonVariant.secondary => FilledButton(
        onPressed: onTap,
        style: style,
        child: content,
      ),
      CairnButtonVariant.ghost ||
      CairnButtonVariant.destructive => TextButton(
        onPressed: onTap,
        style: style,
        child: content,
      ),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel({required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20),
          const SizedBox(width: CairnSpace.sm),
        ],
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}
