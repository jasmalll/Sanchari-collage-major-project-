import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../../router/routes.dart';
import '../../widgets/auth_scaffold.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).signInWithEmail(
            email: _email.text,
            password: _password.text,
          );
      // The router redirect takes over once the session/profile resolve.
    } on SanchariFailure catch (e) {
      if (!mounted) return;
      SanchariToast.error(context, e.message);
      if (e.isEmailNotConfirmed) {
        context.push(Routes.verifyEmail, extra: _email.text.trim());
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
        title: 'Welcome back',
        showSkyline: true,
        subtitle: 'Sign in to continue your journey.',
        children: [
          Form(
            key: _formKey,
            child: Column(
              spacing: AppSpacing.md,
              children: [
                SanchariTextField(
                  label: 'Email',
                  prefixIcon: Icons.mail_outline,
                  autofillHints: const [AutofillHints.email],
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                  enabled: !_busy,
                ),
                SanchariPasswordField(
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) {
                    if (!_busy) _submit();
                  },
                  controller: _password,
                  validator: (v) => (v == null || v.isEmpty) ? 'Password is required' : null,
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: SanchariGhostButton(
              label: 'Forgot password?',
              onPressed: _busy ? null : () => context.push(Routes.forgotPassword),
            ),
          ),
          SanchariPrimaryButton(label: 'Sign in', isLoading: _busy, onPressed: _submit),
          const Row(spacing: AppSpacing.md, children: [
            Expanded(child: Divider()),
            Text('OR'),
            Expanded(child: Divider()),
          ]),
          SanchariSecondaryButton(
            icon: Icons.person_add_alt,
            label: 'Create an account',
            onPressed: _busy ? null : () => context.push(Routes.register),
          ),
        ],
      );
}
