import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../../router/routes.dart';

/// Placeholder organizer dashboard (trip management lands in Phase 7).
class OrganizerDashboardScreen extends ConsumerWidget {
  const OrganizerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final organizer = ref.watch(currentOrganizerProfileProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Organizer'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.go(Routes.profile),
          ),
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
      body: SafeArea(
        child: organizer.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: SanchariShimmerSkeleton.card(),
          ),
          error: (e, _) => SanchariErrorState(
            message: SanchariFailure.from(e).message,
            onRetry: () => ref.invalidate(currentOrganizerProfileProvider),
          ),
          data: (o) => o == null
              ? SanchariEmptyState(
                  icon: Icons.storefront_outlined,
                  title: 'No organizer profile yet',
                  subtitle: 'Complete your organizer application to get started.',
                  actionLabel: 'Open application',
                  onAction: () => context.go(Routes.becomeOrganizer),
                )
              : SanchariEmptyState(
                  icon: Icons.dashboard_outlined,
                  title: o.businessName,
                  subtitle: 'Your dashboard, trips and bookings arrive in the next release.',
                ),
        ),
      ),
    );
  }
}
