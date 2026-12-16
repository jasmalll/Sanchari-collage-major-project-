import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

/// Shown while the admin's profile row loads after a session restore.
class AdminSplashScreen extends ConsumerWidget {
  const AdminSplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProfileProvider);
    return Scaffold(
      body: Center(
        child: profile.hasError
            ? SanchariErrorState(
                message: SanchariFailure.from(profile.error!).message,
                onRetry: () => ref.invalidate(currentUserProfileProvider),
              )
            : profile.hasValue && profile.value == null
                ? SanchariEmptyState(
                    icon: Icons.person_off_outlined,
                    title: 'Profile not found',
                    subtitle: 'No profile exists for this account.',
                    actionLabel: 'Sign out',
                    onAction: () => ref.read(authRepositoryProvider).signOut(),
                  )
                : const CircularProgressIndicator(semanticsLabel: 'Loading'),
      ),
    );
  }
}
