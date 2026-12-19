import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../core/theme/cairn_colors.dart';
import '../../../core/theme/cairn_tokens.dart';
import '../../../core/widgets/cairn_button.dart';
import '../../../core/widgets/cairn_mark.dart';
import '../../../core/widgets/cairn_text_field.dart';
import '../../../core/widgets/form_error.dart';
import '../../../core/widgets/form_screen.dart';
import '../data/auth_errors.dart';
import '../state/auth_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _showPassword = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) {
      return;
    }
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = 'Enter your email and password.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .signIn(email: email, password: password);
    } on Exception catch (error) {
      if (mounted) {
        setState(() => _error = authErrorMessage(error));
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormScreen(
      leading: const CairnMark(),
      title: 'Log in',
      message: 'Welcome back.',
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CairnTextField(
                label: 'Email',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
              ),
              const SizedBox(height: CairnSpace.lg),
              CairnTextField(
                label: 'Password',
                controller: _password,
                obscureText: !_showPassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => _submit(),
                suffix: IconButton(
                  tooltip: _showPassword ? 'Hide password' : 'Show password',
                  color: CairnColors.textMuted,
                  icon: Icon(
                    _showPassword
                        ? PhosphorIconsRegular.eyeSlash
                        : PhosphorIconsRegular.eye,
                  ),
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: CairnSpace.xl),
        FormError(_error),
        CairnButton(label: 'Log in', loading: _loading, onPressed: _submit),
        const SizedBox(height: CairnSpace.sm),
        CairnButton(
          label: 'New here? Create an account',
          variant: CairnButtonVariant.ghost,
          onPressed: _loading ? null : () => context.go('/signup'),
        ),
      ],
    );
  }
}
