import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'sanchari_ui.dart';

/// Smoke screen with sample data. Not a production screen.
class SanchariPreviewScreen extends ConsumerStatefulWidget {
  const SanchariPreviewScreen({super.key});

  @override
  ConsumerState<SanchariPreviewScreen> createState() => _PreviewState();
}

class _PreviewState extends ConsumerState<SanchariPreviewScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => SanchariResponsiveScaffold(
        title: 'Sanchari UI Kit',
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            icon: const Icon(Icons.brightness_6),
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(Theme.of(context).brightness),
          ),
        ],
        destinations: const [
          SanchariDestination(icon: Icons.widgets, label: 'Components'),
          SanchariDestination(icon: Icons.hourglass_empty, label: 'States'),
        ],
        selectedIndex: _index,
        onSelected: (i) => setState(() => _index = i),
        body: ListView(
          key: ValueKey(_index),
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            for (final child in _index == 0 ? _components(context) : _states(context))
              Padding(padding: const EdgeInsets.only(bottom: AppSpacing.md), child: child),
          ],
        ),
      );

  List<Widget> _components(BuildContext context) => [
        SanchariPrimaryButton(label: 'Show toast', onPressed: () => SanchariToast.success(context, 'Saved')),
        SanchariSecondaryButton(label: 'Confirm dialog', onPressed: () => SanchariConfirmDialog.show(context, title: 'Cancel booking?', message: 'Sample dialog.')),
        SanchariGhostButton(label: 'Bottom sheet', onPressed: () => SanchariBottomSheet.show<void>(context, child: const Text('Sample sheet'))),
        const SanchariPrimaryButton(label: 'Loading', onPressed: null, isLoading: true),
        const SanchariSearchField(),
        SanchariTextField(label: 'Email', validator: (v) => (v ?? '').contains('@') ? null : 'Enter a valid email'),
        const SanchariPasswordField(),
        const Wrap(spacing: AppSpacing.sm, children: [SanchariStatusBadge('confirmed'), SanchariStatusBadge('pending'), SanchariStatusBadge('rejected')]),
        const SanchariTripCard(title: 'Sample trip', destination: 'Munnar', durationDays: 3, price: 12500, seatsLeft: 14, rating: 4.5),
      ];

  List<Widget> _states(BuildContext context) => [
        const SanchariOfflineBanner(isOffline: true),
        const SanchariShimmerSkeleton.card(),
        const SanchariShimmerSkeleton.list(),
        const SanchariShimmerSkeleton.tripCards(count: 1),
        const SanchariShimmerSkeleton.tiles(count: 3),
        SanchariCountUpText(value: 12500, format: formatInr, style: Theme.of(context).textTheme.headlineSmall),
        const SanchariEmptyState(icon: Icons.luggage, title: 'No trips yet', subtitle: 'Sample empty state.'),
        SanchariErrorState(message: 'Sample error.', onRetry: () => SanchariToast.info(context, 'Retrying')),
      ];
}
