import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../widgets/booking_detail_widgets.dart';
import '../widgets/payment_receipt_card.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentState();
}

class _PaymentState extends ConsumerState<PaymentScreen> {
  late final Timer _timer;
  PaymentConfirmationResult? _result;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _pay(Booking booking, bool succeed) async {
    if (_busy || !(booking.holdExpiresAt?.isAfter(DateTime.now()) ?? false)) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result =
          await ref.read(paymentRepositoryProvider).confirmSandboxPayment(
                bookingId: booking.id,
                bookingReference: booking.bookingReference,
                amount: booking.totalAmount,
                succeed: succeed,
              );
      if (!mounted) return;
      setState(() => _result = result);
      ref
        ..invalidate(bookingDetailProvider(booking.id))
        ..invalidate(myBookingsProvider)
        ..invalidate(tripDetailProvider(booking.tripId))
        ..invalidate(notificationsProvider);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e is PaymentException
          ? e.message
          : 'Payment could not be completed. Check your connection.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Payment')),
        body: _result != null
            ? _success(_result!)
            : ref.watch(bookingDetailProvider(widget.bookingId)).when(
                  loading: () => const SanchariShimmerSkeleton.list(),
                  error: (_, _) => SanchariErrorState(
                    message: 'Could not load this booking.',
                    onRetry: () => ref
                        .invalidate(bookingDetailProvider(widget.bookingId)),
                  ),
                  data: _checkout,
                ),
      );

  Widget _page(List<Widget> children) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: children,
          ),
        ),
      );

  Widget _success(PaymentConfirmationResult r) => _page([
        PaymentReceiptCard(
          bookingReference: r.bookingReference,
          paymentReference: r.paymentId,
          amount: r.amount,
          simulated: ref.read(paymentRepositoryProvider).isSimulated,
        ),
        SanchariPrimaryButton(
          label: 'View booking',
          onPressed: () => context.go('/bookings/${r.bookingId}'),
        ),
        SanchariSecondaryButton(
            label: 'Go Home', onPressed: () => context.go('/home')),
      ]);

  Widget _checkout(BookingDetailBundle bundle) {
    final theme = Theme.of(context);
    final b = bundle.booking;
    final left =
        b.holdExpiresAt?.difference(DateTime.now()) ?? Duration.zero;
    final pending = b.status == 'pending_payment';
    final active = pending && left > Duration.zero;
    String two(int n) => n.toString().padLeft(2, '0');
    String day(DateTime d) => '${two(d.day)}/${two(d.month)}/${d.year}';
    final departure = bundle.departure;
    Widget meta(IconData icon, String text) => Row(
          spacing: AppSpacing.sm,
          children: [
            Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
            Expanded(child: Text(text)),
          ],
        );
    return _page([
      SanchariSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            Text(bundle.tripTitle, style: theme.textTheme.titleMedium),
            meta(Icons.confirmation_number_outlined,
                'Booking ${b.bookingReference}'),
            if (departure != null)
              meta(
                Icons.calendar_today_outlined,
                departure.endDate == null
                    ? day(departure.startDate)
                    : '${day(departure.startDate)} to ${day(departure.endDate!)}',
              ),
            meta(Icons.people_outline, 'Seats: ${b.seatsCount}'),
            Divider(
              height: AppSpacing.md,
              thickness: 0.5,
              color: theme.colorScheme.outlineVariant,
            ),
            Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(child: Text('Total', style: theme.textTheme.labelLarge)),
                Text(formatInr(b.totalAmount),
                    style: AppTypography.tabular(theme.textTheme.headlineSmall)),
              ],
            ),
            if (active)
              Row(
                spacing: AppSpacing.sm,
                children: [
                  Icon(Icons.timer_outlined,
                      size: 16, color: theme.colorScheme.onSurfaceVariant),
                  const Expanded(child: Text('Time left')),
                  Text(formatHoldRemaining(left),
                      style: AppTypography.tabular(theme.textTheme.titleMedium)),
                ],
              ),
          ],
        ),
      ),
      if (active) ...[
        const SanchariInfoBanner(
          icon: Icons.science_outlined,
          label: 'Sandbox / Test Mode',
          message: 'No real money is charged.',
        ),
        if (_busy)
          const SanchariInfoBanner(
            label: 'Processing payment',
            message: 'Please keep this screen open.',
            showProgress: true,
          ),
        if (_error != null)
          SanchariInfoBanner(
            icon: Icons.error_outline,
            tone: SanchariBannerTone.error,
            label: 'Payment not completed',
            message: _error,
          ),
        SanchariPrimaryButton(
          label: _error == null ? 'Simulate successful payment' : 'Retry Payment',
          isLoading: _busy,
          onPressed: () => _pay(b, true),
        ),
        SanchariSecondaryButton(
          label: 'Simulate failed payment',
          onPressed: _busy ? null : () => _pay(b, false),
        ),
      ] else ...[
        SanchariSurfaceCard(
          child: Column(
            spacing: AppSpacing.sm,
            children: [
              SanchariStatusBadge(pending ? 'expired' : b.status),
              Text(
                pending || b.status == 'expired'
                    ? 'Your seat hold has expired. Payment is disabled.'
                    : 'This booking is not awaiting payment.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        SanchariPrimaryButton(
          label: 'Back to trip',
          onPressed: () => context.go('/trips/${b.tripId}'),
        ),
        SanchariSecondaryButton(
          label: 'View booking',
          onPressed: () => context.go('/bookings/${b.id}'),
        ),
      ],
    ]);
  }
}
