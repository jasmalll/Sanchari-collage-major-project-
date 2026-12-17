import 'package:material_ui/material_ui.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

const tripNavy = Color(0xFF0B1F4D);
const tripSky = Color(0xFF29A9F5);
const tripGradient = LinearGradient(colors: [tripNavy, Color(0xFF0D5AA7)]);

/// Rounded card; a sky-blue border marks the selected one.
class DetailCard extends StatelessWidget {
  const DetailCard({super.key, required this.child, this.highlighted = false});
  final Widget child;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: colors.surface,
        elevation: 1,
        shadowColor: tripNavy.withValues(alpha: 0.3),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: highlighted ? tripSky : colors.outlineVariant, width: highlighted ? 2 : 1),
        ),
        child: child,
      ),
    );
  }
}

/// Icon card that expands when it has content.
class DetailSection extends StatelessWidget {
  const DetailSection({super.key, required this.icon, required this.title, required this.emptyText, required this.children});
  final IconData icon;
  final String title;
  final String emptyText;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final leading = CircleAvatar(backgroundColor: tripSky.withValues(alpha: 0.15), child: Icon(icon, color: tripSky));
    final heading = Text(title, style: Theme.of(context).textTheme.titleMedium);
    return DetailCard(
      child: children.isEmpty
          ? ListTile(leading: leading, title: heading, subtitle: Text(emptyText))
          : ExpansionTile(
              initiallyExpanded: true,
              shape: const Border(),
              leading: leading,
              title: heading,
              children: children,
            ),
    );
  }
}

/// Swipeable trip photos with the title laid over a dark scrim.
class TripHero extends StatelessWidget {
  const TripHero({super.key, required this.title, required this.subtitle, required this.tags, required this.images});
  final String title;
  final String subtitle;
  final List<String> tags;

  /// (url, semantic label); a null url shows the placeholder.
  final List<(String?, String)> images;

  @override
  Widget build(BuildContext context) {
    const fallback = DecoratedBox(
      decoration: BoxDecoration(gradient: tripGradient),
      child: Align(alignment: Alignment(0.8, -0.5), child: Icon(Icons.landscape, size: 72, color: Colors.white38)),
    );
    final text = Theme.of(context).textTheme;
    return DetailCard(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 240),
        child: Stack(alignment: Alignment.bottomLeft, children: [
          Positioned.fill(
            child: PageView(children: [
              for (final (url, label) in images)
                url == null
                    ? fallback
                    : Image.network(url, fit: BoxFit.cover, semanticLabel: label, errorBuilder: (_, _, _) => fallback),
            ]),
          ),
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x330B1F4D), Color(0xE60B1F4D)],
                  ),
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.sm,
                children: [
                  Text(title, style: text.headlineSmall?.copyWith(color: Colors.white)),
                  Text(subtitle, style: text.bodyMedium?.copyWith(color: Colors.white)),
                  Wrap(spacing: AppSpacing.sm, children: [for (final t in tags) Chip(label: Text(t))]),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class BookNowButton extends StatelessWidget {
  const BookNowButton({super.key, required this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
        opacity: onPressed == null ? 0.5 : 1,
        duration: AppMotion.normal,
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: tripGradient, borderRadius: BorderRadius.circular(AppRadius.pill)),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.transparent,
              disabledForegroundColor: Colors.white,
            ),
            onPressed: onPressed,
            icon: const Icon(Icons.flight_takeoff),
            label: const Text('Book Now'),
          ),
        ),
      );
}
