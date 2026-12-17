import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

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
        const Center(child: SanchariStatusBadge('confirmed')),
        if (ref.read(paymentRepositoryProvider).isSimulated)
          const Text('Simulated only: no payment or booking change was saved.'),
        Text('Booking ${r.bookingReference}'),
        Text('Payment ${r.paymentId}'),
        Text('Paid ${formatInr(r.amount)}',
            style: AppTypography.tabular(
                Theme.of(context).textTheme.headlineSmall)),
        SanchariPrimaryButton(
          label: 'View booking',
          onPressed: () => context.go('/bookings/${r.bookingId}'),
        ),
        SanchariSecondaryButton(
            label: 'Go Home', onPressed: () => context.go('/home')),
      ]);

  Widget _checkout(BookingDetailBundle bundle) {
    final b = bundle.booking;
    final left =
        b.holdExpiresAt?.difference(DateTime.now()) ?? Duration.zero;
    final pending = b.status == 'pending_payment';
    final active = pending && !left.isNegative && left > Duration.zero;
    String two(int n) => n.toString().padLeft(2, '0');
    String day(DateTime d) => '${two(d.day)}/${two(d.month)}/${d.year}';
    final departure = bundle.departure;
    return _page([
      SanchariSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            Text(bundle.tripTitle,
                style: Theme.of(context).textTheme.titleMedium),
            Text('Booking ${b.bookingReference}'),
            if (departure != null)
              Text(departure.endDate == null
                  ? day(departure.startDate)
                  : '${day(departure.startDate)} to ${day(departure.endDate!)}'),
            Text('Seats: ${b.seatsCount}'),
            Text(formatInr(b.totalAmount),
                style: AppTypography.tabular(
                    Theme.of(context).textTheme.headlineSmall)),
            if (active)
              Text('Time left ${two(left.inMinutes)}:${two(left.inSeconds % 60)}',
                  style: AppTypography.tabular(
                      Theme.of(context).textTheme.titleMedium)),
          ],
        ),
      ),
      if (active) ...[
        const Text('Sandbox / Test Mode. No real money is charged.'),
        if (_error != null) Text(_error!, textAlign: TextAlign.center),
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
        Center(child: SanchariStatusBadge(pending ? 'expired' : b.status)),
        Text(
          pending || b.status == 'expired'
              ? 'Your seat hold has expired. Payment is disabled.'
              : 'This booking is not awaiting payment.',
          textAlign: TextAlign.center,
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
