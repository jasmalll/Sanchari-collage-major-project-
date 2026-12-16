import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../router/admin_router.dart';
import '../widgets/admin_card_layout.dart';

class AdminLoginScreen extends ConsumerStatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  ConsumerState<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends ConsumerState<AdminLoginScreen> {
  static const unauthorizedMessage =
      'Unauthorized: this console is only for active Sanchari administrators.';

  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final inProgress = ref.read(adminLoginInProgressProvider.notifier);
    final auth = ref.read(authRepositoryProvider);
    final profiles = ref.read(profileRepositoryProvider);
    ref.read(adminNoticeProvider.notifier).state = null;
    // Keep the router from reacting to the new session until the role check ends.
    inProgress.state = true;

    try {
      final response = await auth.signInWithEmail(email: _email.text, password: _password.text);
      final user = response.user;
      final profile = user == null
          ? null
          : await profiles.fetchProfile(user.id, attempts: 2);

      if (profile == null || !profile.isAdmin || !profile.isActive) {
        await auth.signOut();
        if (mounted) setState(() => _error = unauthorizedMessage);
      }
    } on SanchariFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      inProgress.state = false;
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notice = ref.watch(adminNoticeProvider);
    final message = _error ?? notice;
    final theme = Theme.of(context);
    return AdminCardLayout(
      title: 'Admin sign in',
      subtitle: 'Restricted access. Two-factor authentication is required.',
      children: [
        if (message != null)
          Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: theme.colorScheme.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Row(
                spacing: AppSpacing.sm,
                children: [
                  Icon(Icons.error_outline, color: theme.colorScheme.error),
                  Expanded(child: Text(message)),
                ],
              ),
            ),
          ),
        Form(
          key: _formKey,
          child: Column(
            spacing: AppSpacing.md,
            children: [
              SanchariTextField(
                label: 'Email',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
                enabled: !_busy,
              ),
              SanchariPasswordField(
                controller: _password,
                validator: (v) => (v == null || v.isEmpty) ? 'Password is required' : null,
              ),
            ],
          ),
        ),
        SanchariPrimaryButton(label: 'Sign in', isLoading: _busy, onPressed: _submit),
      ],
    );
  }
}
