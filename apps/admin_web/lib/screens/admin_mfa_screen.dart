import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../widgets/admin_card_layout.dart';

/// Enrols a TOTP factor (first sign-in) or challenges an enrolled one.
/// Successful verification upgrades the session to `aal2`; the router then
/// opens the dashboard.
class AdminMfaScreen extends ConsumerStatefulWidget {
  const AdminMfaScreen({super.key});

  @override
  ConsumerState<AdminMfaScreen> createState() => _AdminMfaScreenState();
}

class _AdminMfaScreenState extends ConsumerState<AdminMfaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();

  bool _loading = true;
  bool _busy = false;
  String? _loadError;
  String? _factorId;
  bool _enrolling = false;
  String? _otpUri;
  String? _secret;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    final auth = ref.read(authRepositoryProvider);
    try {
      final factors = await auth.listFactors();
      if (factors.totp.isNotEmpty) {
        _factorId = factors.totp.first.id;
        _enrolling = false;
      } else {
        // Clear abandoned enrolments so a fresh QR code can be issued.
        for (final f in factors.all) {
          if (f.factorType == FactorType.totp && f.status == FactorStatus.unverified) {
            await auth.unenrollFactor(f.id);
          }
        }
        final enrol = await auth.enrollTotp(
          friendlyName: 'Sanchari Admin ${DateTime.now().millisecondsSinceEpoch}',
        );
        _factorId = enrol.id;
        _otpUri = enrol.totp?.uri;
        _secret = enrol.totp?.secret;
        _enrolling = true;
      }
    } on SanchariFailure catch (e) {
      _loadError = e.message;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _verify() async {
    final factorId = _factorId;
    if (factorId == null || !_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).challengeAndVerifyTotp(
            factorId: factorId,
            code: _code.text,
          );
      // Session is now aal2; the router redirect opens the dashboard.
    } on SanchariFailure catch (e) {
      if (mounted) {
        _code.clear();
        SanchariToast.error(context, e.message);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final signOut = SanchariGhostButton(
      label: 'Sign out',
      onPressed: () => ref.read(authRepositoryProvider).signOut(),
    );

    if (_loading) {
      return const AdminCardLayout(
        title: 'Two-factor authentication',
        children: [Center(child: CircularProgressIndicator(semanticsLabel: 'Loading'))],
      );
    }
    if (_loadError != null) {
      return AdminCardLayout(
        title: 'Two-factor authentication',
        children: [
          SanchariErrorState(message: _loadError!, onRetry: _load),
          signOut,
        ],
      );
    }

    return AdminCardLayout(
      title: _enrolling ? 'Set up two-factor authentication' : 'Enter your authenticator code',
      subtitle: _enrolling
          ? 'Scan the QR code with an authenticator app (Google Authenticator, Authy, 1Password), then enter the 6-digit code.'
          : 'Open your authenticator app and enter the current 6-digit code.',
      children: [
        if (_enrolling && _otpUri != null)
          Center(
            child: Container(
              color: const Color(0xFFFFFFFF),
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: QrImageView(data: _otpUri!, size: 200),
            ),
          ),
        if (_enrolling && _secret != null) ...[
          const Text('Can\'t scan? Enter this key manually:'),
          SelectableText(_secret!),
        ],
        Form(
          key: _formKey,
          child: SanchariTextField(
            label: '6-digit code',
            controller: _code,
            keyboardType: TextInputType.number,
            validator: Validators.otp,
            enabled: !_busy,
          ),
        ),
        SanchariPrimaryButton(
          label: _enrolling ? 'Verify & enable' : 'Verify',
          isLoading: _busy,
          onPressed: _verify,
        ),
        signOut,
      ],
    );
  }
}
