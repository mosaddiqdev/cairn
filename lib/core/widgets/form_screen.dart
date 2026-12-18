import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_tokens.dart';
import 'screen_title.dart';

/// A full screen form: an optional mark, a serif title, one line of explanation,
/// then the fields.
class FormScreen extends StatelessWidget {
  const FormScreen({
    super.key,
    required this.title,
    required this.message,
    required this.children,
    this.leading,
  });

  final String title;
  final String message;
  final List<Widget> children;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final top = leading;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(
            CairnSpace.xl - 4,
            CairnSpace.xl,
            CairnSpace.xl - 4,
            CairnSpace.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (top != null) ...[top, const SizedBox(height: CairnSpace.xl)],
              ScreenTitle(title),
              const SizedBox(height: CairnSpace.sm),
              Text(
                message,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: CairnColors.textMuted),
              ),
              const SizedBox(height: CairnSpace.xl),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
