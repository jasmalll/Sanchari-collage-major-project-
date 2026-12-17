import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../widgets/brand_scenes.dart';

/// Shown while the session is restored and the profile row is loaded.
/// Navigation itself is decided by the router redirect (see redirect.dart).
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentAuthUserProvider);
    final profile = ref.watch(currentUserProfileProvider);
    final theme = Theme.of(context);

    Widget body = Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.md,
      children: [
        Icon(Icons.explore, size: 72, color: theme.colorScheme.primary),
        Text('Sanchari', style: theme.textTheme.displaySmall),
        const SizedBox(height: AppSpacing.sm),
        const CircularProgressIndicator(semanticsLabel: 'Loading'),
      ],
    );

    if (user != null) {
      if (profile.hasError) {
        body = SanchariErrorState(
          message: SanchariFailure.from(profile.error!).message,
          onRetry: () => ref.invalidate(currentUserProfileProvider),
        );
      } else if (profile.hasValue && profile.value == null) {
        body = SanchariEmptyState(
          icon: Icons.person_off_outlined,
          title: 'Setting up your profile',
          subtitle: 'Your profile is not ready yet. Try again in a moment.',
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(currentUserProfileProvider),
        );
      }
    }

    final failed = user != null && (profile.hasError || profile.hasValue && profile.value == null);
    if (!failed) {
      // The travel scene appears only when loading is genuinely slow.
      return const Scaffold(body: _Loading());
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SanchariOfflineBanner(
              isOffline: profile.hasError &&
                  SanchariFailure.from(profile.error!).isOffline,
            ),
            Expanded(child: Center(child: body)),
            if (user != null && (profile.hasError || profile.valueOrNull == null && profile.hasValue))
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: SanchariGhostButton(
                  label: 'Sign out',
                  onPressed: () => ref.read(authRepositoryProvider).signOut(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Loading extends StatefulWidget {
  const _Loading();

  @override
  State<_Loading> createState() => _LoadingState();
}

class _LoadingState extends State<_Loading> {
  late final Timer _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 900), () => setState(() => _slow = true));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: BrandScene(key: ValueKey(_slow), travel: _slow),
      );
}
