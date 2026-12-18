import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

/// The error panel for a failed load: a clear offline message when there is no
/// connection, otherwise [fallback]. Both offer a retry.
class LoadFailure extends StatelessWidget {
  const LoadFailure({
    super.key,
    required this.error,
    required this.fallback,
    required this.onRetry,
  });

  final Object error;
  final String fallback;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (SanchariFailure.from(error).isOffline) {
      return SanchariEmptyState(
        icon: Icons.wifi_off,
        title: 'You are offline',
        subtitle: 'Check your connection and try again.',
        actionLabel: 'Retry',
        onAction: onRetry,
      );
    }
    return SanchariErrorState(message: fallback, onRetry: onRetry);
  }
}

/// Uniform horizontal padding for list screens, wide enough for thumbs and
/// capped so cards do not stretch edge to edge on tablets.
class ContentColumn extends StatelessWidget {
  const ContentColumn({super.key, required this.child, this.maxWidth = 640});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}
