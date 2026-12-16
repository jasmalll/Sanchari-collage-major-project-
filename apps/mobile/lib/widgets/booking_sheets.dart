import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Star rating and optional comment. Pops `true` once submitted.
class ReviewSheet extends ConsumerStatefulWidget {
  const ReviewSheet({super.key, required this.booking});

  final Booking booking;

  @override
  ConsumerState<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends ConsumerState<ReviewSheet> {
  final _comment = TextEditingController();
  int _rating = 0;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final userId = ref.read(currentAuthUserProvider)?.id;
    if (userId == null) {
      setState(() => _error = 'Please sign in again.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final comment = _comment.text.trim();
      await ref.read(travelerBookingRepositoryProvider).submitReview(
            tripId: widget.booking.tripId,
            bookingId: widget.booking.id,
            userId: userId,
            rating: _rating,
            comment: comment.isEmpty ? null : comment,
          );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e is PostgrestException && e.code == '23505'
            ? 'You have already reviewed this booking.'
            : 'Could not submit your review. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          const SizedBox.shrink(),
          Text('Rate your trip',
              style: Theme.of(context).textTheme.titleMedium),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              for (var star = 1; star <= 5; star++)
                IconButton(
                  key: ValueKey('star-$star'),
                  tooltip: '$star ${star == 1 ? 'star' : 'stars'}',
                  isSelected: star <= _rating,
                  icon: Icon(star <= _rating ? Icons.star : Icons.star_border),
                  onPressed:
                      _busy ? null : () => setState(() => _rating = star),
                ),
            ],
          ),
          TextFormField(
            controller: _comment,
            enabled: !_busy,
            maxLines: 3,
            maxLength: 1000,
            decoration: const InputDecoration(labelText: 'Comment (optional)'),
          ),
          if (_error != null)
            Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          SanchariPrimaryButton(
            label: 'Submit review',
            isLoading: _busy,
            onPressed: _rating == 0 ? null : _submit,
          ),
        ],
      );
}

/// Subject and description for a complaint. Pops `true` once submitted.
class SupportSheet extends ConsumerStatefulWidget {
  const SupportSheet({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<SupportSheet> createState() => _SupportSheetState();
}

class _SupportSheetState extends ConsumerState<SupportSheet> {
  final _form = GlobalKey<FormState>();
  final _subject = TextEditingController();
  final _description = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _subject.dispose();
    _description.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? 'Required' : null;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final userId = ref.read(currentAuthUserProvider)?.id;
    if (userId == null) {
      setState(() => _error = 'Please sign in again.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(travelerBookingRepositoryProvider).createComplaint(
            userId: userId,
            bookingId: widget.bookingId,
            subject: _subject.text.trim(),
            description: _description.text.trim(),
          );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Could not send your issue. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            const SizedBox.shrink(),
            Text('Tell us what went wrong',
                style: Theme.of(context).textTheme.titleMedium),
            TextFormField(
              controller: _subject,
              enabled: !_busy,
              maxLength: 120,
              validator: _required,
              decoration: const InputDecoration(labelText: 'Subject'),
            ),
            TextFormField(
              controller: _description,
              enabled: !_busy,
              maxLines: 4,
              maxLength: 2000,
              validator: _required,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            if (_error != null)
              Text(_error!,
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.error)),
            SanchariPrimaryButton(
              label: 'Submit issue',
              isLoading: _busy,
              onPressed: _submit,
            ),
          ],
        ),
      );
}
