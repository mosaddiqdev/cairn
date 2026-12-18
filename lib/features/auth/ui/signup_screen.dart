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

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _showPassword = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _validate(String name, String email, String password) {
    if (name.isEmpty) {
      return 'Enter your name.';
    }
    if (name.length > 40) {
      return 'Use a name up to 40 characters.';
    }
    if (!email.contains('@') || !email.contains('.')) {
      return 'Enter a valid email address.';
    }
    if (password.length < 8) {
      return 'Use at least 8 characters for your password.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_loading) {
      return;
    }
    final name = _name.text.trim();
    final email = _email.text.trim();
    final password = _password.text;
    final problem = _validate(name, email, password);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .signUp(name: name, email: email, password: password);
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
      title: 'Create your account',
      message: 'Your name is what your friends will see.',
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CairnTextField(
                label: 'Name',
                controller: _name,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.givenName],
              ),
              const SizedBox(height: CairnSpace.lg),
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
                hint: 'At least 8 characters',
                controller: _password,
                obscureText: !_showPassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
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
        CairnButton(
          label: 'Create account',
          loading: _loading,
          onPressed: _submit,
        ),
        const SizedBox(height: CairnSpace.sm),
        CairnButton(
          label: 'I already have an account',
          variant: CairnButtonVariant.ghost,
          onPressed: _loading ? null : () => context.go('/login'),
        ),
      ],
    );
  }
}
