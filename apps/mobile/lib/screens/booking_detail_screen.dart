import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../widgets/booking_sheets.dart';

String _words(String status) {
  final text = status.replaceAll('_', ' ');
  return text.isEmpty ? 'Unknown' : text[0].toUpperCase() + text.substring(1);
}

class BookingDetailScreen extends ConsumerWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(bookingDetailProvider(bookingId));
    return Scaffold(
      appBar: AppBar(title: const Text('Booking details')),
      body: detail.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: SanchariShimmerSkeleton.list(),
        ),
        error: (error, _) =>
            error is PostgrestException && error.code == 'PGRST116'
                ? const SanchariEmptyState(
                    icon: Icons.search_off,
                    title: 'Booking not found',
                    subtitle: 'It may not exist or belong to another account.',
                  )
                : SanchariErrorState(
                    message: 'Could not load this booking.',
                    onRetry: () =>
                        ref.invalidate(bookingDetailProvider(bookingId)),
                  ),
        data: (bundle) => RefreshIndicator(
          onRefresh: () =>
              ref.refresh(bookingDetailProvider(bookingId).future),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                _Header(bundle),
                if (bundle.booking.status == 'pending_payment' &&
                    (bundle.booking.holdExpiresAt?.isAfter(DateTime.now()) ??
                        false))
                  SanchariPrimaryButton(
                    label: 'Pay Now',
                    icon: Icons.lock_outline,
                    onPressed: () => context.go('/bookings/$bookingId/pay'),
                  ),
                _Timeline(bundle),
                _Travelers(bundle.travelers),
                _PriceBreakdown(bundle.booking),
                if (bundle.booking.status == 'confirmed')
                  SanchariPrimaryButton(
                    label: 'Write a Review',
                    icon: Icons.star_outline,
                    onPressed: () => _openSheet(
                      context,
                      ref,
                      ReviewSheet(booking: bundle.booking),
                      'Thanks, your review was submitted.',
                    ),
                  ),
                SanchariSecondaryButton(
                  label: 'Raise Support Issue',
                  icon: Icons.support_agent,
                  onPressed: () => _openSheet(
                    context,
                    ref,
                    SupportSheet(bookingId: bundle.booking.id),
                    'Your support issue was raised.',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openSheet(
    BuildContext context,
    WidgetRef ref,
    Widget sheet,
    String successMessage,
  ) async {
    final sent = await SanchariBottomSheet.show<bool>(context, child: sheet);
    if (sent != true || !context.mounted) return;
    ref.invalidate(bookingDetailProvider(bookingId));
    SanchariToast.success(context, successMessage);
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SanchariSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            ...children,
          ],
        ),
      );
}

class _Header extends StatelessWidget {
  const _Header(this.bundle);

  final BookingDetailBundle bundle;

  @override
  Widget build(BuildContext context) {
    final booking = bundle.booking;
    final cover = bundle.tripCoverUrl;
    return _Section(
      title: bundle.tripTitle,
      children: [
        if (cover != null && cover.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                cover,
                fit: BoxFit.cover,
                semanticLabel: bundle.tripTitle,
                errorBuilder: (_, _, _) => const Center(
                  child: Icon(Icons.landscape, size: 48),
                ),
              ),
            ),
          ),
        if (bundle.tripDestination.isNotEmpty) Text(bundle.tripDestination),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SelectableText(booking.bookingReference),
            IconButton(
              tooltip: 'Copy booking reference',
              icon: const Icon(Icons.copy, size: 18),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: booking.bookingReference));
                if (context.mounted) SanchariToast.info(context, 'Booking reference copied.');
              },
            ),
            SanchariStatusBadge(booking.status),
          ],
        ),
        Text(bundle.formattedDates),
        Text('Seats: ${booking.seatsCount}'),
      ],
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline(this.bundle);

  final BookingDetailBundle bundle;

  @override
  Widget build(BuildContext context) {
    final steps = bundle.statusHistory.isEmpty
        ? [(bundle.booking.status, bundle.booking.updatedAt, null)]
        : [
            for (final h in bundle.statusHistory)
              (h.toStatus, h.createdAt, h.remarks),
          ];
    return _Section(
      title: 'Status timeline',
      children: [
        for (final (status, date, remarks) in steps)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              SanchariStatusBadge.iconFor(status),
              color: SanchariStatusBadge.colorFor(status, Theme.of(context).brightness),
            ),
            title: Text(_words(status)),
            subtitle: Text([
              BookingDetailBundle.formatDateTime(date),
              if (remarks != null && remarks.isNotEmpty) remarks,
            ].join('\n')),
          ),
      ],
    );
  }
}

class _Travelers extends StatelessWidget {
  const _Travelers(this.travelers);

  final List<BookingTraveler> travelers;

  @override
  Widget build(BuildContext context) => _Section(
        title: 'Travelers',
        children: [
          if (travelers.isEmpty) const Text('No traveler details added.'),
          for (final t in travelers)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(t.fullName.trim().isEmpty ? '?' : t.fullName.trim()[0].toUpperCase()),
                ),
                title: Text(t.fullName),
                subtitle: Text([
                  'Age: ${t.age ?? 'Not provided'}',
                  'Gender: ${t.gender == null ? 'Not provided' : _words(t.gender!)}',
                  'Phone: ${t.phone ?? 'Not provided'}',
                ].join('\n')),
              ),
            ),
        ],
      );
}

class _PriceBreakdown extends StatelessWidget {
  const _PriceBreakdown(this.booking);

  final Booking booking;

  Widget _line(String label, String value, [TextStyle? style]) => Row(
        spacing: AppSpacing.sm,
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: AppTypography.tabular(style)),
        ],
      );

  @override
  Widget build(BuildContext context) => _Section(
        title: 'Price breakdown',
        children: [
          _line(
            '${formatInr(booking.unitPrice)} × ${booking.seatsCount}',
            formatInr(booking.unitPrice * booking.seatsCount),
          ),
          _line('Subtotal', formatInr(booking.subtotalAmount)),
          if (booking.discountAmount > 0)
            _line('Discount', '−${formatInr(booking.discountAmount)}'),
          _line('GST', formatInr(booking.taxAmount)),
          const Divider(),
          _line('Total', formatInr(booking.totalAmount),
              Theme.of(context).textTheme.titleMedium),
        ],
      );
}
