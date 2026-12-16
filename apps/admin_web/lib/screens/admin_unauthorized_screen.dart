import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';

import '../router/admin_router.dart';

/// Transient screen: a signed-in user who is not an active admin is signed
/// out immediately, and the login screen shows why.
class AdminUnauthorizedScreen extends ConsumerStatefulWidget {
  const AdminUnauthorizedScreen({super.key});

  @override
  ConsumerState<AdminUnauthorizedScreen> createState() => _AdminUnauthorizedScreenState();
}

class _AdminUnauthorizedScreenState extends ConsumerState<AdminUnauthorizedScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _signOut());
  }

  Future<void> _signOut() async {
    ref.read(adminNoticeProvider.notifier).state =
        'This account is not authorised to use the Sanchari admin console.';
    try {
      await ref.read(authRepositoryProvider).signOut();
    } on SanchariFailure {
      // The router keeps the user here; the button below retries.
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              const Icon(Icons.gpp_bad_outlined, size: 48),
              const Text('Unauthorized access'),
              TextButton(onPressed: _signOut, child: const Text('Sign out')),
            ],
          ),
        ),
      );
}
