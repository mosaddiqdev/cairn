import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_tokens.dart';
import 'screen_title.dart';

/// A full screen form: a serif title, one line of explanation, then the fields.
class FormScreen extends StatelessWidget {
  const FormScreen({
    super.key,
    required this.title,
    required this.message,
    required this.children,
  });

  final String title;
  final String message;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(
            CairnSpace.lg,
            CairnSpace.xxl,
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
              const SizedBox(height: CairnSpace.xl),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
