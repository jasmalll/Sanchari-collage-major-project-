import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../widgets/booking_detail_widgets.dart';
import '../widgets/booking_sheets.dart';

class BookingDetailScreen extends ConsumerWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(bookingDetailProvider(bookingId));
    final bundle = detail.valueOrNull;
    final hold = bundle?.booking.holdExpiresAt;
    final payHold = bundle != null &&
            bundle.booking.status == 'pending_payment' &&
            hold != null &&
            hold.isAfter(DateTime.now())
        ? hold
        : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Booking details')),
      bottomNavigationBar: payHold == null
          ? null
          : BookingPayBar(
              holdExpiresAt: payHold,
              onPay: () => context.go('/bookings/$bookingId/pay'),
            ),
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
                BookingHeroCard(bundle),
                BookingTimelineCard(bundle),
                BookingTravelersCard(bundle.travelers),
                BookingPriceCard(bundle.booking),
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
