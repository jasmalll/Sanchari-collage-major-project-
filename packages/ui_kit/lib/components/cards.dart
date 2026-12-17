import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../tokens/tokens.dart';

class SanchariSurfaceCard extends StatefulWidget {
  const SanchariSurfaceCard({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(AppSpacing.md)});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  State<SanchariSurfaceCard> createState() => _SurfaceState();
}

class _SurfaceState extends State<SanchariSurfaceCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final content = Padding(padding: widget.padding, child: widget.child);
    return AnimatedScale(
      scale: _pressed && !still ? 0.98 : 1,
      duration: still ? Duration.zero : AppMotion.fast,
      curve: AppMotion.curve,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: AppElevation.soft,
        ),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: widget.onTap == null
              ? content
              : InkWell(
                  onTap: widget.onTap,
                  onHighlightChanged: (v) => setState(() => _pressed = v),
                  child: content,
                ),
        ),
      ),
    );
  }
}

class SanchariStatusBadge extends StatelessWidget {
  const SanchariStatusBadge(this.status, {super.key});

  /// A booking, trip approval or KYC status, e.g. `confirmed` or `in_review`.
  final String status;

  static Color colorFor(String status, Brightness b) {
    final d = b == Brightness.dark;
    return switch (status.toLowerCase()) {
      'confirmed' || 'completed' || 'approved' || 'published' || 'verified' || 'paid' => d ? AppColors.successDark : AppColors.success,
      'pending' || 'pending_payment' || 'pending_review' || 'in_review' || 'submitted' => d ? AppColors.warningDark : AppColors.warning,
      'cancelled' || 'rejected' || 'failed' || 'expired' || 'suspended' => d ? AppColors.errorDark : AppColors.error,
      'refunded' => d ? AppColors.infoDark : AppColors.info,
      _ => d ? AppColors.mutedDark : AppColors.muted,
    };
  }

  static IconData iconFor(String status) => switch (status.toLowerCase()) {
        'pending_payment' => Icons.hourglass_top,
        'confirmed' || 'completed' || 'approved' => Icons.check_circle,
        'expired' => Icons.timer_off_outlined,
        'cancelled' || 'rejected' => Icons.cancel_outlined,
        'refunded' => Icons.undo,
        _ => Icons.info_outline,
      };

  @override
  Widget build(BuildContext context) {
    final color = colorFor(status, Theme.of(context).brightness);
    final words = status.replaceAll('_', ' ');
    final text = words.isEmpty ? 'Unknown' : words[0].toUpperCase() + words.substring(1);
    return Semantics(
      label: 'Status: $text',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, spacing: AppSpacing.xs, children: [
          Icon(iconFor(status), size: 14, color: color),
          Flexible(child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color, fontWeight: FontWeight.w600))),
        ]),
      ),
    );
  }
}

/// Display formatting only; prices are computed server-side.
String formatInr(num amount) => NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: amount == amount.roundToDouble() ? 0 : 2,
    ).format(amount);

class SanchariTripCard extends StatelessWidget {
  const SanchariTripCard({super.key, required this.title, required this.destination, required this.durationDays, required this.price, required this.seatsLeft, this.rating, this.imageUrl, this.onTap});

  final String title;
  final String destination;
  final int durationDays;
  final double price;
  final int seatsLeft;
  final double? rating;
  final String? imageUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const fallback = Center(child: Icon(Icons.landscape, size: 48, semanticLabel: 'No cover image'));
    final url = imageUrl;
    return SanchariSurfaceCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: url == null || url.isEmpty
                ? fallback
                : Image.network(url, fit: BoxFit.cover, semanticLabel: title, errorBuilder: (_, _, _) => fallback),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                Wrap(spacing: AppSpacing.sm, children: [
                  Text(destination, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
                  Text('$durationDays ${durationDays == 1 ? 'day' : 'days'}'),
                  if (rating != null) Text('★ ${rating!.toStringAsFixed(1)}', semanticsLabel: 'Rated ${rating!.toStringAsFixed(1)} out of 5'),
                ]),
                Text(title, style: theme.textTheme.titleMedium),
                Wrap(spacing: AppSpacing.md, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Text(formatInr(price), style: AppTypography.tabular(theme.textTheme.headlineSmall)),
                  Chip(label: Text(seatsLeft <= 0 ? 'Sold out' : '$seatsLeft ${seatsLeft == 1 ? 'seat' : 'seats'} left', style: AppTypography.tabular(theme.textTheme.bodySmall))),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
