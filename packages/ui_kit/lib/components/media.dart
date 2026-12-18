import 'package:material_ui/material_ui.dart';

import '../tokens/tokens.dart';

/// A cover image that fills its parent. Shows a soft gradient with an icon
/// while loading, when [url] is null or empty, and when the image fails.
class SanchariCoverImage extends StatelessWidget {
  const SanchariCoverImage({
    super.key,
    required this.url,
    this.semanticLabel,
    this.iconSize = 40,
  });

  final String? url;
  final String? semanticLabel;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fallback = DecoratedBox(
      key: const ValueKey('cover-fallback'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primary.withValues(alpha: 0.22),
            scheme.secondary.withValues(alpha: 0.12),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.landscape_outlined,
          size: iconSize,
          color: scheme.primary.withValues(alpha: 0.7),
          semanticLabel: 'No cover image',
        ),
      ),
    );
    final src = url;
    if (src == null || src.isEmpty) return fallback;
    return Image.network(
      src,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      semanticLabel: semanticLabel,
      loadingBuilder: (_, child, progress) =>
          progress == null ? child : fallback,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

/// A subtle dashed rule, used between receipt sections.
class SanchariDashedDivider extends StatelessWidget {
  const SanchariDashedDivider({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 1,
        width: double.infinity,
        child: CustomPaint(
          painter: _DashPainter(Theme.of(context).colorScheme.outlineVariant),
        ),
      );
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dash = AppSpacing.xs + 2, gap = AppSpacing.xs + 2;
    for (double x = 0; x < size.width; x += dash + gap) {
      canvas.drawLine(Offset(x, 0), Offset(x + dash, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
