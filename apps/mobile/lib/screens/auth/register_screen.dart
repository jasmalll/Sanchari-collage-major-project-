import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../../router/routes.dart';
import '../../widgets/auth_scaffold.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final response = await ref.read(authRepositoryProvider).signUpWithEmail(
            email: _email.text,
            password: _password.text,
            fullName: _name.text,
            phone: _phone.text,
          );
      if (!mounted) return;
      if (response.session == null) {
        SanchariToast.success(context, 'Account created. Check your inbox to verify your email.');
        context.go(Routes.verifyEmail, extra: _email.text.trim());
      }
      // With a session, the router redirect takes over.
    } on SanchariFailure catch (e) {
      if (mounted) SanchariToast.error(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
        title: 'Create your account',
        subtitle: 'Join Sanchari and start exploring.',
        showBack: true,
        onBack: () => context.canPop() ? context.pop() : context.go(Routes.login),
        children: [
          Form(
            key: _formKey,
            child: Column(
              spacing: AppSpacing.md,
              children: [
                SanchariTextField(
                  label: 'Full name',
                  prefixIcon: Icons.person_outline,
                  autofillHints: const [AutofillHints.name],
                  controller: _name,
                  validator: Validators.fullName,
                  enabled: !_busy,
                ),
                SanchariTextField(
                  label: 'Email',
                  prefixIcon: Icons.mail_outline,
                  autofillHints: const [AutofillHints.email],
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                  enabled: !_busy,
                ),
                SanchariTextField(
                  label: 'Phone (optional)',
                  prefixIcon: Icons.phone_outlined,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  validator: Validators.optionalPhone,
                  enabled: !_busy,
                ),
                SanchariPasswordField(controller: _password, validator: Validators.password),
                SanchariPasswordField(
                  label: 'Confirm password',
                  textInputAction: TextInputAction.done,
                  controller: _confirm,
                  validator: (v) => Validators.confirmPassword(v, _password.text),
                ),
              ],
            ),
          ),
          SanchariPrimaryButton(label: 'Create account', isLoading: _busy, onPressed: _submit),
          SanchariGhostButton(
            label: 'Already have an account? Sign in',
            onPressed: _busy ? null : () => context.go(Routes.login),
          ),
        ],
      );
}
