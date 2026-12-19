import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/cairn_colors.dart';
import '../../../core/theme/cairn_tokens.dart';
import '../../../core/widgets/cairn_button.dart';
import '../../../core/widgets/cairn_mark.dart';
import '../../../core/widgets/screen_title.dart';

/// The first screen for people who are signed out.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  CairnSpace.xl - 4,
                  CairnSpace.xxl + CairnSpace.xl,
                  CairnSpace.xl - 4,
                  CairnSpace.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CairnMark(scale: 2.5),
                    const SizedBox(height: CairnSpace.xl),
                    const ScreenTitle("Say what you'll do. Own what you did."),
                    const SizedBox(height: CairnSpace.sm),
                    Text(
                      'Plan your day with your friends, and see how everyone is getting on.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: CairnColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: CairnSpace.xl),
                    const _Step(when: 'Morning', what: 'Plan your tasks'),
                    const Divider(),
                    const _Step(when: 'Day', what: 'Tick them off'),
                    const Divider(),
                    const _Step(when: 'Night', what: 'Review how it went'),
                    const Spacer(),
                    const SizedBox(height: CairnSpace.xl),
                    CairnButton(
                      label: 'Get started',
                      onPressed: () => context.go('/signup'),
                    ),
                    const SizedBox(height: CairnSpace.sm),
                    CairnButton(
                      label: 'I already have an account',
                      variant: CairnButtonVariant.ghost,
                      onPressed: () => context.go('/login'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.when, required this.what});

  final String when;
  final String what;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          SizedBox(
            width: 84,
            child: Text(
              when,
              style: textTheme.bodyLarge?.copyWith(
                color: CairnColors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(child: Text(what, style: textTheme.bodyLarge)),
        ],
      ),
    );
  }
}
