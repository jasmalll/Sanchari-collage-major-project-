import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../../router/app_router.dart';
import '../../widgets/auth_scaffold.dart';

/// Shown after the user opens the password-recovery link (Supabase signs them
/// in with a recovery session; the router forces this screen).
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).updatePassword(_password.text);
      if (!mounted) return;
      SanchariToast.success(context, 'Password updated.');
      ref.read(passwordRecoveryProvider.notifier).state = false;
    } on SanchariFailure catch (e) {
      if (mounted) SanchariToast.error(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
        title: 'Choose a new password',
        children: [
          Form(
            key: _formKey,
            child: Column(
              spacing: AppSpacing.md,
              children: [
                SanchariPasswordField(
                  label: 'New password',
                  controller: _password,
                  validator: Validators.password,
                ),
                SanchariPasswordField(
                  label: 'Confirm new password',
                  controller: _confirm,
                  validator: (v) => Validators.confirmPassword(v, _password.text),
                ),
              ],
            ),
          ),
          SanchariPrimaryButton(label: 'Update password', isLoading: _busy, onPressed: _submit),
        ],
      );
}
