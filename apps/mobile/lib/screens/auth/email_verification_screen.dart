import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../../router/routes.dart';
import '../../widgets/auth_scaffold.dart';

class EmailVerificationScreen extends ConsumerStatefulWidget {
  const EmailVerificationScreen({super.key, this.email});

  final String? email;

  @override
  ConsumerState<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends ConsumerState<EmailVerificationScreen> {
  static const _cooldownSeconds = 30;
  Timer? _timer;
  int _cooldown = 0;
  bool _busy = false;

  String? get _email => widget.email ?? ref.read(currentAuthUserProvider)?.email;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    setState(() => _cooldown = _cooldownSeconds);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _cooldown--);
      if (_cooldown <= 0) t.cancel();
    });
  }

  Future<void> _resend() async {
    final email = _email;
    if (email == null || email.isEmpty) {
      SanchariToast.error(context, 'No email address to verify. Please sign in again.');
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).resendVerificationEmail(email);
      if (!mounted) return;
      SanchariToast.success(context, 'Verification email sent to $email.');
      _startCooldown();
    } on SanchariFailure catch (e) {
      if (mounted) SanchariToast.error(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _backToLogin() async {
    if (ref.read(currentAuthUserProvider) != null) {
      await ref.read(authRepositoryProvider).signOut();
    }
    if (mounted) context.go(Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    final email = _email;
    return AuthScaffold(
      title: 'Verify your email',
      subtitle: email == null
          ? 'We sent you a verification link.'
          : 'We sent a verification link to $email. Open it, then sign in.',
      children: [
        const Icon(Icons.mark_email_unread_outlined, size: 72),
        SanchariPrimaryButton(
          label: _cooldown > 0 ? 'Resend in ${_cooldown}s' : 'Resend email',
          isLoading: _busy,
          onPressed: _cooldown > 0 ? null : _resend,
        ),
        SanchariSecondaryButton(label: 'Back to sign in', onPressed: _backToLogin),
      ],
    );
  }
}
