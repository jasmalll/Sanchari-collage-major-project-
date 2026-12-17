import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

class AccountSettingsScreen extends ConsumerStatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  ConsumerState<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends ConsumerState<AccountSettingsScreen> {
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

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).updatePassword(_password.text);
      if (!mounted) return;
      _password.clear();
      _confirm.clear();
      SanchariToast.success(context, 'Password changed.');
    } on SanchariFailure catch (e) {
      if (mounted) SanchariToast.error(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _logout() async {
    final ok = await SanchariConfirmDialog.show(
      context,
      title: 'Log out?',
      message: 'You will need to sign in again.',
      confirmLabel: 'Log out',
    );
    if (!ok) return;
    try {
      await ref.read(authRepositoryProvider).signOut();
    } on SanchariFailure catch (e) {
      if (mounted) SanchariToast.error(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text('Theme', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                ButtonSegment(value: ThemeMode.system, label: Text('System')),
              ],
              selected: {ref.watch(themeModeProvider)},
              onSelectionChanged: (v) => ref.read(themeModeProvider.notifier).set(v.first),
            ),
            const Divider(),
            const SizedBox(height: AppSpacing.sm),
            Text('Change password', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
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
                  SizedBox(
                    width: double.infinity,
                    child: SanchariPrimaryButton(
                      label: 'Update password',
                      isLoading: _busy,
                      onPressed: _changePassword,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SanchariSecondaryButton(label: 'Log out', icon: Icons.logout, onPressed: _logout),
          ],
        ),
      ),
    );
  }
}
