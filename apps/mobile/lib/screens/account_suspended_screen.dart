import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

class AccountSuspendedScreen extends ConsumerWidget {
  const AccountSuspendedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SanchariEmptyState(
                  icon: Icons.block,
                  title: 'Account suspended',
                  subtitle: 'Your account has been suspended. If you think this is a mistake, '
                      'please contact Sanchari support.',
                  actionLabel: 'Check status again',
                  onAction: () => ref.invalidate(currentUserProfileProvider),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: SanchariSecondaryButton(
                  label: 'Sign out',
                  icon: Icons.logout,
                  onPressed: () => ref.read(authRepositoryProvider).signOut(),
                ),
              ),
            ],
          ),
        ),
      );
}
