import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

/// Placeholder admin layout; real modules arrive in Phase 8.
class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  int _index = 0;

  static const _destinations = <SanchariDestination>[
    SanchariDestination(icon: Icons.dashboard_outlined, label: 'Dashboard'),
    SanchariDestination(icon: Icons.verified_user_outlined, label: 'Organizers'),
    SanchariDestination(icon: Icons.travel_explore, label: 'Trips'),
    SanchariDestination(icon: Icons.receipt_long_outlined, label: 'Bookings'),
  ];

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(currentUserProfileProvider);
    return SanchariResponsiveScaffold(
      title: 'Sanchari Admin',
      destinations: _destinations,
      selectedIndex: _index,
      onSelected: (i) => setState(() => _index = i),
      actions: [
        IconButton(
          tooltip: 'Toggle theme',
          icon: const Icon(Icons.brightness_6),
          onPressed: () => ref.read(themeModeProvider.notifier).toggle(Theme.of(context).brightness),
        ),
        IconButton(
          tooltip: 'Sign out',
          icon: const Icon(Icons.logout),
          onPressed: () => ref.read(authRepositoryProvider).signOut(),
        ),
      ],
      body: profile.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: SanchariShimmerSkeleton.card(),
        ),
        error: (e, _) => SanchariErrorState(
          message: SanchariFailure.from(e).message,
          onRetry: () => ref.invalidate(currentUserProfileProvider),
        ),
        data: (p) => SanchariEmptyState(
          icon: _destinations[_index].icon,
          title: '${_destinations[_index].label} is coming soon',
          subtitle: p == null
              ? 'Admin modules arrive in the next release.'
              : 'Signed in as ${p.fullName ?? p.email ?? p.id} (MFA verified). '
                  'Admin modules arrive in the next release.',
        ),
      ),
    );
  }
}
