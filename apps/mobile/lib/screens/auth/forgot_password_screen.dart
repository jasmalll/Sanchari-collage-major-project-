import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../../router/routes.dart';
import '../../widgets/auth_scaffold.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).sendPasswordResetEmail(_email.text);
      if (!mounted) return;
      setState(() => _sent = true);
      SanchariToast.success(context, 'If that email is registered, a reset link is on its way.');
    } on SanchariFailure catch (e) {
      if (mounted) SanchariToast.error(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
        title: 'Forgot password?',
        subtitle: 'Enter your email and we will send you a reset link.',
        showBack: true,
        onBack: () => context.canPop() ? context.pop() : context.go(Routes.login),
        children: [
          Form(
            key: _formKey,
            child: SanchariTextField(
              label: 'Email',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
              enabled: !_busy,
            ),
          ),
          SanchariPrimaryButton(
            label: _sent ? 'Send again' : 'Send reset link',
            isLoading: _busy,
            onPressed: _submit,
          ),
          if (_sent)
            const Text(
              'Open the link in the email on this device to choose a new password.',
              textAlign: TextAlign.center,
            ),
        ],
      );
}
