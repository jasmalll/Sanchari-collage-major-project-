import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

class TravelerShell extends StatelessWidget {
  const TravelerShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Explore'),
            NavigationDestination(icon: Icon(Icons.luggage_outlined), selectedIcon: Icon(Icons.luggage), label: 'Bookings'),
            NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Wishlist'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      );
}

enum TravelerTab {
  home('Home', Icons.home_outlined),
  explore('Explore', Icons.explore_outlined),
  bookings('Bookings', Icons.luggage_outlined),
  wishlist('Wishlist', Icons.favorite_border);

  const TravelerTab(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Placeholder shell content until Phase 6 wires trips, bookings and wishlist.
class TravelerTabPlaceholder extends ConsumerWidget {
  const TravelerTabPlaceholder({super.key, required this.tab});

  final TravelerTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProfileProvider);
    final name = profile.valueOrNull?.fullName?.trim();
    final greeting = (name == null || name.isEmpty) ? null : 'Hi $name';

    return Scaffold(
      appBar: AppBar(title: Text(tab == TravelerTab.home && greeting != null ? greeting : tab.label)),
      body: SafeArea(
        child: SanchariEmptyState(
          icon: tab.icon,
          title: '${tab.label} is coming soon',
          subtitle: 'Trips, bookings and your wishlist arrive in the next release.',
        ),
      ),
    );
  }
}
