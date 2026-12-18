import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import 'booking_detail_widgets.dart';

/// Ticket-style receipt for a successful payment.
class PaymentReceiptCard extends StatelessWidget {
  const PaymentReceiptCard({
    super.key,
    required this.bookingReference,
    required this.paymentReference,
    required this.amount,
    this.simulated = false,
  });

  final String bookingReference;
  final String paymentReference;
  final num amount;
  final bool simulated;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final green = successTone(theme.brightness);
    final still = MediaQuery.disableAnimationsOf(context);

    Widget row(String label, Widget value) => Row(
          spacing: AppSpacing.sm,
          children: [
            Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
            value,
          ],
        );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppElevation.soft,
      ),
      child: SanchariSurfaceCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: still ? 1 : 0, end: 1),
                duration: still ? Duration.zero : const Duration(milliseconds: 600),
                builder: (_, t, child) => Opacity(
                  opacity: t.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: Curves.easeOutBack.transform(t),
                    child: child,
                  ),
                ),
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: green.withValues(alpha: 0.12),
                  ),
                  child: Icon(Icons.check_rounded,
                      size: 40, color: green, semanticLabel: 'Payment successful'),
                ),
              ),
            ),
            Text(
              'Payment successful',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            if (simulated)
              Text(
                'Simulated only: no payment or booking change was saved.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            const SanchariDashedDivider(),
            row(
              'Booking reference',
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SelectableText(bookingReference,
                      style: AppTypography.tabular(theme.textTheme.labelLarge)),
                  IconButton(
                    tooltip: 'Copy booking reference',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.copy, size: 18),
                    onPressed: () async {
                      await Clipboard.setData(
                          ClipboardData(text: bookingReference));
                      if (context.mounted) {
                        SanchariToast.info(context, 'Booking reference copied.');
                      }
                    },
                  ),
                ],
              ),
            ),
            row(
              'Payment reference',
              Text(paymentReference,
                  style: AppTypography.tabular(theme.textTheme.labelLarge)),
            ),
            const SanchariDashedDivider(),
            row(
              'Amount paid',
              Text(formatInr(amount),
                  style: AppTypography.tabular(theme.textTheme.headlineSmall)
                      .copyWith(color: green)),
            ),
          ],
        ),
      ),
    );
  }
}
