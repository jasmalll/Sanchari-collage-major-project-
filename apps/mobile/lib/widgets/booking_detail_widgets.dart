import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

/// `Pending payment` for `pending_payment`; `Male` for `male`.
String capitalizedWords(String value) {
  final text = value.replaceAll('_', ' ').trim();
  return text.isEmpty ? 'Unknown' : text[0].toUpperCase() + text.substring(1);
}

/// `mm:ss`, or `h:mm:ss` from an hour up. Never negative.
String formatHoldRemaining(Duration left) {
  final total = left.isNegative ? 0 : left.inSeconds;
  String two(int n) => n.toString().padLeft(2, '0');
  final h = total ~/ 3600, m = (total % 3600) ~/ 60, s = total % 60;
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}

Color successTone(Brightness b) =>
    b == Brightness.dark ? AppColors.successDark : AppColors.success;

/// Hero cover, title, reference, status, dates and seats in one elevated card.
class BookingHeroCard extends StatelessWidget {
  const BookingHeroCard(this.bundle, {super.key});

  final BookingDetailBundle bundle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final booking = bundle.booking;
    Widget meta(IconData icon, String text) => Row(
          spacing: AppSpacing.sm,
          children: [
            Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
            Expanded(child: Text(text)),
          ],
        );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppElevation.soft,
      ),
      child: SanchariSurfaceCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  SanchariCoverImage(
                    url: bundle.tripCoverUrl,
                    semanticLabel: bundle.tripTitle,
                    iconSize: 56,
                  ),
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 48,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x00000000), Color(0x33000000)],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sm,
                children: [
                  Text(bundle.tripTitle, style: theme.textTheme.titleMedium),
                  if (bundle.tripDestination.isNotEmpty)
                    meta(Icons.location_on_outlined, bundle.tripDestination),
                  Row(
                    spacing: AppSpacing.sm,
                    children: [
                      Flexible(
                        child: SelectableText(
                          booking.bookingReference,
                          style: AppTypography.tabular(theme.textTheme.bodyMedium),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Copy booking reference',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.copy, size: 18),
                        onPressed: () async {
                          await Clipboard.setData(
                              ClipboardData(text: booking.bookingReference));
                          if (context.mounted) {
                            SanchariToast.info(
                                context, 'Booking reference copied.');
                          }
                        },
                      ),
                      const Spacer(),
                      SanchariStatusBadge(booking.status),
                    ],
                  ),
                  meta(Icons.calendar_today_outlined, bundle.formattedDates),
                  meta(Icons.people_outline, 'Seats: ${booking.seatsCount}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Status history joined by a vertical rail that blends the colours of
/// neighbouring statuses.
class BookingTimelineCard extends StatelessWidget {
  const BookingTimelineCard(this.bundle, {super.key});

  final BookingDetailBundle bundle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final List<(String, DateTime, String?)> steps = bundle.statusHistory.isEmpty
        ? [(bundle.booking.status, bundle.booking.updatedAt, null)]
        : [
            for (final h in bundle.statusHistory)
              (h.toStatus, h.createdAt, h.remarks),
          ];
    Color color(String status) =>
        SanchariStatusBadge.colorFor(status, theme.brightness);
    return SanchariSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text('Status timeline', style: theme.textTheme.titleMedium),
          ),
          for (final (i, (status, date, remarks)) in steps.indexed)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [
                  SizedBox(
                    width: 32,
                    child: Column(
                      children: [
                        _Node(
                          status: status,
                          color: color(status),
                          current: i == steps.length - 1,
                        ),
                        if (i < steps.length - 1)
                          Expanded(
                            child: Container(
                              key: ValueKey('timeline-rail-$i'),
                              width: 2,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    color(status).withValues(alpha: 0.6),
                                    color(steps[i + 1].$1)
                                        .withValues(alpha: 0.6),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                          bottom: i < steps.length - 1 ? AppSpacing.md : 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            capitalizedWords(status),
                            style: theme.textTheme.labelLarge,
                          ),
                          Text(
                            BookingDetailBundle.formatDateTime(date),
                            style: AppTypography.tabular(theme.textTheme.bodySmall),
                          ),
                          if (remarks != null && remarks.isNotEmpty)
                            Text(remarks, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.status, required this.color, required this.current});

  final String status;
  final Color color;
  final bool current;

  @override
  Widget build(BuildContext context) => Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: current ? 0.18 : 0.1),
          border: Border.all(
              color: color.withValues(alpha: current ? 0.9 : 0.4),
              width: current ? 2 : 1),
        ),
        child: Icon(SanchariStatusBadge.iconFor(status), size: 16, color: color),
      );
}

/// One elevated card; traveler rows are separated by hairlines.
class BookingTravelersCard extends StatelessWidget {
  const BookingTravelersCard(this.travelers, {super.key});

  final List<BookingTraveler> travelers;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SanchariSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Travelers', style: theme.textTheme.titleMedium),
          if (travelers.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.sm),
              child: Text('No traveler details added.'),
            ),
          for (final (i, t) in travelers.indexed) ...[
            if (i > 0)
              Divider(
                height: AppSpacing.lg,
                thickness: 0.5,
                color: theme.colorScheme.outlineVariant,
              ),
            if (i == 0) const SizedBox(height: AppSpacing.md),
            _TravelerRow(t),
          ],
        ],
      ),
    );
  }
}

class _TravelerRow extends StatelessWidget {
  const _TravelerRow(this.traveler);

  final BookingTraveler traveler;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = traveler.fullName.trim();
    final age = traveler.age;
    final gender = traveler.gender;
    final phone = traveler.phone;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
          foregroundColor: theme.colorScheme.primary,
          child: Text(name.isEmpty ? '?' : name[0].toUpperCase()),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Text(traveler.fullName, style: theme.textTheme.labelLarge),
              if (gender != null && gender.isNotEmpty || age != null)
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (gender != null && gender.isNotEmpty)
                      Text(capitalizedWords(gender),
                          style: theme.textTheme.bodyMedium),
                    if (age != null) _AgePill(age),
                  ],
                ),
              if (phone != null && phone.isNotEmpty)
                Row(
                  spacing: AppSpacing.xs + 2,
                  children: [
                    Icon(Icons.phone_outlined,
                        size: 14, color: theme.colorScheme.onSurfaceVariant),
                    Text(phone, style: AppTypography.tabular(theme.textTheme.bodyMedium)),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AgePill extends StatelessWidget {
  const _AgePill(this.age);

  final int age;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm, vertical: 2),
        child: Text(
          '$age ${age == 1 ? 'yr' : 'yrs'}',
          style: AppTypography.tabular(theme.textTheme.bodySmall)
              .copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// `price × seats`, subtotal, discount, GST and a bold total.
class BookingPriceCard extends StatelessWidget {
  const BookingPriceCard(this.booking, {super.key});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget line(String label, String value, {TextStyle? style, Color? color}) {
      final base = style ?? theme.textTheme.bodyMedium;
      return Row(
        spacing: AppSpacing.sm,
        children: [
          Expanded(child: Text(label, style: base?.copyWith(color: color))),
          Text(value, style: AppTypography.tabular(base?.copyWith(color: color))),
        ],
      );
    }

    return SanchariSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text('Price breakdown', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          line(
            '${formatInr(booking.unitPrice)} × ${booking.seatsCount}',
            formatInr(booking.unitPrice * booking.seatsCount),
          ),
          line('Subtotal', formatInr(booking.subtotalAmount)),
          if (booking.discountAmount > 0)
            line('Discount', '−${formatInr(booking.discountAmount)}',
                color: successTone(theme.brightness)),
          line('GST (5%)', formatInr(booking.taxAmount)),
          Divider(
            height: AppSpacing.md,
            thickness: 0.5,
            color: theme.colorScheme.outlineVariant,
          ),
          line(
            'Total',
            formatInr(booking.totalAmount),
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Bottom bar with the live hold countdown and a Pay Now button. Once the
/// hold runs out it swaps to an expired notice with no way to pay.
class BookingPayBar extends StatefulWidget {
  const BookingPayBar({
    super.key,
    required this.holdExpiresAt,
    required this.onPay,
  });

  final DateTime holdExpiresAt;
  final VoidCallback onPay;

  @override
  State<BookingPayBar> createState() => _PayBarState();
}

class _PayBarState extends State<BookingPayBar> {
  Timer? _timer;

  Duration get _left => widget.holdExpiresAt.difference(DateTime.now());

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
      if (_left <= Duration.zero) _timer?.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final left = _left;
    final active = left > Duration.zero;
    final warn = active && left < const Duration(minutes: 2);
    final tone = active
        ? (warn
            ? (theme.brightness == Brightness.dark
                ? AppColors.errorDark
                : AppColors.error)
            : theme.colorScheme.onSurface)
        : theme.colorScheme.onSurfaceVariant;
    return Material(
      color: theme.colorScheme.surface,
      elevation: 8,
      shadowColor: const Color(0x33000000),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      active ? 'Hold expires in' : 'Seat hold expired',
                      style: theme.textTheme.bodySmall,
                    ),
                    if (active)
                      Text(
                        formatHoldRemaining(left),
                        key: const ValueKey('hold-countdown'),
                        style: AppTypography.tabular(theme.textTheme.headlineSmall)
                            .copyWith(color: tone),
                      ),
                  ],
                ),
              ),
              if (active)
                SanchariPrimaryButton(
                  label: 'Pay Now',
                  icon: Icons.lock_outline,
                  onPressed: widget.onPay,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
