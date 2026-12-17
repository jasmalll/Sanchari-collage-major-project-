import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../widgets/traveler_form_card.dart';

class TripBookingScreen extends ConsumerStatefulWidget {
  const TripBookingScreen({super.key, required this.tripId, this.departureId});

  final String tripId;
  final String? departureId;

  @override
  ConsumerState<TripBookingScreen> createState() => _BookingState();
}

class _BookingState extends ConsumerState<TripBookingScreen> {
  final _form = GlobalKey<FormState>();
  final _couponText = TextEditingController();
  final _travelers = <TravelerFields>[TravelerFields()];

  String? _picked;
  CouponValidationResult? _coupon;
  String? _couponError;
  bool _checkingCoupon = false;
  int _couponRequest = 0;
  bool _submitting = false;
  String? _key;
  String? _keyPayload;
  BookingHoldResult? _hold;

  @override
  void initState() {
    super.initState();
    _picked = widget.departureId;
  }

  @override
  void dispose() {
    _couponText.dispose();
    for (final t in _travelers) {
      t.dispose();
    }
    super.dispose();
  }

  TripDeparture? _selected(List<TripDeparture> departures) {
    final open = departures.where((d) => d.remainingSeats > 0);
    return open.where((d) => d.id == _picked).firstOrNull ?? open.firstOrNull;
  }

  void _dropTravelers(int keep) {
    final removed = _travelers.sublist(keep);
    _travelers.removeRange(keep, _travelers.length);
    // Their text fields are still mounted until the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final t in removed) {
        t.dispose();
      }
    });
  }

  void _setSeats(int count, TripDeparture departure) {
    setState(() {
      if (count > _travelers.length) {
        _travelers.add(TravelerFields());
      } else {
        _dropTravelers(count);
      }
    });
    _refreshCoupon(departure);
  }

  void _pick(TripDeparture departure) {
    setState(() {
      _picked = departure.id;
      if (_travelers.length > departure.remainingSeats) {
        _dropTravelers(departure.remainingSeats);
      }
    });
    _refreshCoupon(departure);
  }

  /// A discount depends on the subtotal, so it is rechecked when that changes.
  void _refreshCoupon(TripDeparture departure) {
    final code = _coupon?.code ?? (_checkingCoupon ? _couponText.text : null);
    if (code != null) _applyCoupon(code, departure);
  }

  Future<void> _applyCoupon(String code, TripDeparture departure) async {
    final request = ++_couponRequest;
    setState(() {
      _coupon = null;
      _couponError = null;
      _checkingCoupon = true;
    });
    CouponValidationResult? result;
    String? error;
    try {
      result = await ref.read(checkoutRepositoryProvider).validateCoupon(
            code: code,
            tripId: widget.tripId,
            subtotal: FareBreakdown(
                    unitPrice: departure.pricePerSeat, seats: _travelers.length)
                .subtotal,
          );
    } on FormatException catch (e) {
      error = e.message;
    } catch (e) {
      error = SanchariFailure.from(e).message;
    }
    if (!mounted || request != _couponRequest) return;
    setState(() {
      _coupon = result;
      _couponError = error;
      _checkingCoupon = false;
    });
  }

  void _removeCoupon() {
    _couponRequest++;
    setState(() {
      _coupon = null;
      _couponError = null;
      _checkingCoupon = false;
      _couponText.clear();
    });
  }

  Future<void> _lockSeats(TripDeparture departure) async {
    if (!_form.currentState!.validate()) {
      SanchariToast.error(context, 'Check the traveler details.');
      return;
    }
    FocusScope.of(context).unfocus();
    final travelers = [for (final t in _travelers) t.toInput()];
    final code = _coupon?.code;
    // Retrying an identical request reuses the key, so it cannot book twice.
    // Any change to the request needs a new key, or the server would replay
    // the earlier booking.
    final payload = jsonEncode(
        [departure.id, code, for (final t in travelers) t.toJson()]);
    if (payload != _keyPayload) {
      _keyPayload = payload;
      _key = newIdempotencyKey();
    }
    setState(() => _submitting = true);
    try {
      final hold =
          await ref.read(checkoutRepositoryProvider).createBookingHold(
                tripId: widget.tripId,
                departureId: departure.id,
                seatsCount: travelers.length,
                travelers: travelers,
                couponCode: code,
                idempotencyKey: _key!,
              );
      if (!mounted) return;
      ref
        ..invalidate(myBookingsProvider)
        ..invalidate(tripDetailProvider(widget.tripId));
      setState(() => _hold = hold);
    } catch (e) {
      if (!mounted) return;
      SanchariToast.error(context, SanchariFailure.from(e).message);
      // Seats or departure status may have changed.
      ref.invalidate(tripDetailProvider(widget.tripId));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _startAgain() {
    setState(() {
      _hold = null;
      _key = null;
      _keyPayload = null;
    });
    _removeCoupon();
    ref.invalidate(tripDetailProvider(widget.tripId));
  }

  @override
  Widget build(BuildContext context) {
    final hold = _hold;
    return Scaffold(
      appBar: AppBar(title: const Text('Book trip')),
      body: hold != null
          ? _HoldCard(hold: hold, onStartAgain: _startAgain)
          : ref.watch(tripDetailProvider(widget.tripId)).when(
                loading: () => const SanchariShimmerSkeleton.list(),
                error: (_, _) => SanchariErrorState(
                    message: 'Could not load booking details.',
                    onRetry: () =>
                        ref.invalidate(tripDetailProvider(widget.tripId))),
                data: _checkout,
              ),
    );
  }

  Widget _checkout(TripDetailBundle bundle) {
    final departure = _selected(bundle.departures);
    if (departure == null) {
      return const SanchariEmptyState(
          icon: Icons.event_busy,
          title: 'No seats available',
          subtitle: 'This trip has no open departures right now.');
    }
    final theme = Theme.of(context);
    final dates = MaterialLocalizations.of(context);
    final seats = _travelers.length;
    final tooMany = seats > departure.remainingSeats;
    final fare = FareBreakdown(
      unitPrice: departure.pricePerSeat,
      seats: seats,
      discount: _coupon?.discountAmount ?? 0,
    );
    Widget heading(String text) => Padding(
        padding:
            const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
        child: Text(text, style: theme.textTheme.titleMedium));
    // Not a lazy list: every traveler field must stay mounted to be validated.
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: AbsorbPointer(
          absorbing: _submitting,
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(bundle.trip.title, style: theme.textTheme.headlineSmall),
                heading('Departure'),
                for (final d in bundle.departures)
                  ListTile(
                    enabled: d.remainingSeats > 0,
                    selected: d.id == departure.id,
                    leading: Icon(d.id == departure.id
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off),
                    title: Text([d.startDate, d.endDate]
                        .nonNulls
                        .map(dates.formatMediumDate)
                        .join(' – ')),
                    subtitle: Text(d.remainingSeats == 0
                        ? 'Sold out'
                        : '${d.remainingSeats} seats available'),
                    trailing: Text(formatInr(d.pricePerSeat),
                        style: AppTypography.tabular(
                            theme.textTheme.titleMedium)),
                    onTap: () => _pick(d),
                  ),
                heading('Seats'),
                Row(children: [
                  IconButton(
                    tooltip: 'Remove a seat',
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: seats > 1
                        ? () => _setSeats(seats - 1, departure)
                        : null,
                  ),
                  Text('$seats',
                      style:
                          AppTypography.tabular(theme.textTheme.titleMedium)),
                  IconButton(
                    tooltip: 'Add a seat',
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: seats < departure.remainingSeats
                        ? () => _setSeats(seats + 1, departure)
                        : null,
                  ),
                ]),
                if (tooMany)
                  Text(
                      'Only ${departure.remainingSeats} seats are left. '
                      'Remove a traveler to continue.',
                      style: TextStyle(color: theme.colorScheme.error)),
                for (var i = 0; i < seats; i++)
                  TravelerFormCard(
                    key: ObjectKey(_travelers[i]),
                    number: i + 1,
                    fields: _travelers[i],
                  ),
                heading('Promo code'),
                Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.sm,
                    children: [
                      Expanded(
                        child: SanchariTextField(
                          label: 'Coupon code',
                          controller: _couponText,
                          enabled: _coupon == null && !_checkingCoupon,
                        ),
                      ),
                      if (_coupon == null)
                        SanchariSecondaryButton(
                          label: 'Apply',
                          isLoading: _checkingCoupon,
                          onPressed: () =>
                              _applyCoupon(_couponText.text, departure),
                        )
                      else
                        SanchariSecondaryButton(
                            label: 'Remove', onPressed: _removeCoupon),
                    ]),
                if (_couponError != null)
                  Text(_couponError!,
                      style: TextStyle(color: theme.colorScheme.error)),
                if (_coupon != null)
                  Text(
                      '${_coupon!.message}: you save '
                      '${formatInr(_coupon!.discountAmount)}'),
                heading('Fare summary'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(children: [
                      _FareRow(
                          '${formatInr(departure.pricePerSeat)} × $seats',
                          formatInr(fare.subtotal)),
                      _FareRow('Subtotal', formatInr(fare.subtotal)),
                      if (_coupon != null)
                        _FareRow('Discount', '− ${formatInr(fare.discount)}'),
                      _FareRow('GST (5%)', formatInr(fare.tax)),
                      const Divider(),
                      _FareRow('Total', formatInr(fare.total), strong: true),
                    ]),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SanchariPrimaryButton(
                  label: 'Lock Seats & Continue',
                  isLoading: _submitting,
                  onPressed: tooMany || _checkingCoupon
                      ? null
                      : () => _lockSeats(departure),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FareRow extends StatelessWidget {
  const _FareRow(this.label, this.value, {this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final style = strong ? text.titleMedium : text.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(children: [
        Expanded(child: Text(label, style: style)),
        Text(value, style: AppTypography.tabular(style)),
      ]),
    );
  }
}

class _HoldCard extends StatefulWidget {
  const _HoldCard({required this.hold, required this.onStartAgain});

  final BookingHoldResult hold;
  final VoidCallback onStartAgain;

  @override
  State<_HoldCard> createState() => _HoldState();
}

class _HoldState extends State<_HoldCard> {
  late final Timer _timer;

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

  @override
  Widget build(BuildContext context) {
    final hold = widget.hold;
    final theme = Theme.of(context);
    final now = DateTime.now();
    final held = hold.isHeldAt(now);
    final left = held ? hold.holdExpiresAt!.difference(now) : Duration.zero;
    String two(int n) => n.toString().padLeft(2, '0');
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(spacing: AppSpacing.sm, children: [
                Text(held ? 'Seats held' : 'Hold no longer active',
                    style: theme.textTheme.titleMedium),
                Text('Booking ${hold.bookingReference}'),
                Text(formatInr(hold.totalAmount),
                    style: AppTypography.tabular(
                        theme.textTheme.headlineSmall)),
                if (held)
                  Text(
                      'Time left ${two(left.inMinutes)}:'
                      '${two(left.inSeconds % 60)}',
                      style:
                          AppTypography.tabular(theme.textTheme.titleMedium)),
              ]),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (held)
            SanchariPrimaryButton(
              label: 'Proceed to Payment',
              onPressed: () => SanchariToast.info(context,
                  'Online payment is not available in this version yet.'),
            )
          else
            SanchariPrimaryButton(
                label: 'Start again', onPressed: widget.onStartAgain),
          const SizedBox(height: AppSpacing.sm),
          SanchariSecondaryButton(
            label: 'View booking',
            onPressed: () => context.go('/bookings/${hold.bookingId}'),
          ),
        ],
      ),
    );
  }
}
