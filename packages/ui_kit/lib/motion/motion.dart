import 'package:material_ui/material_ui.dart';

import '../tokens/tokens.dart';

/// A subtle fade and upward slide that plays once when the widget first
/// appears. Use [index] to stagger list cards or detail sections: each step
/// starts [AppMotion.stagger] later, capped at [maxStaggered] so long lists do
/// not wait.
///
/// When reduced motion is on (`MediaQuery.disableAnimationsOf`) the child is
/// shown at once, with no controller running.
class SanchariFadeSlideIn extends StatefulWidget {
  const SanchariFadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = 12,
    this.maxStaggered = 8,
  });

  /// Wraps each child in a staggered entrance, in order.
  static List<Widget> stagger(List<Widget> children, {int startIndex = 0}) => [
        for (var i = 0; i < children.length; i++)
          SanchariFadeSlideIn(index: startIndex + i, child: children[i]),
      ];

  final Widget child;

  /// Position in the list; 0 starts immediately.
  final int index;

  /// How far, in logical pixels, the child travels upward while fading in.
  final double offset;

  /// Items past this index share the last delay.
  final int maxStaggered;

  @override
  State<SanchariFadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<SanchariFadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final Duration _delay = AppMotion.stagger *
      (widget.index > widget.maxStaggered ? widget.maxStaggered : widget.index);
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: _delay + AppMotion.entrance);
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      _delay.inMilliseconds / (_delay + AppMotion.entrance).inMilliseconds,
      1,
      curve: AppMotion.curve,
    ),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_started) {
      _started = true;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _curve,
        child: AnimatedBuilder(
          animation: _curve,
          child: widget.child,
          builder: (_, child) => Transform.translate(
            offset: Offset(0, (1 - _curve.value) * widget.offset),
            child: child,
          ),
        ),
      );
}

/// Numeric text with tabular figures that counts up to [value] the first time
/// it appears and animates between values after that. With reduced motion it
/// shows the final text immediately.
///
/// [format] turns the number into text, for example `formatInr`. Whole-number
/// values are rounded while counting so no stray decimals flicker.
class SanchariCountUpText extends StatelessWidget {
  const SanchariCountUpText({
    super.key,
    required this.value,
    this.format,
    this.style,
    this.textAlign,
    this.duration = AppMotion.countUp,
  });

  final num value;
  final String Function(num value)? format;
  final TextStyle? style;
  final TextAlign? textAlign;
  final Duration duration;

  String _text(num n) => format == null ? n.round().toString() : format!(n);

  @override
  Widget build(BuildContext context) {
    final textStyle =
        AppTypography.tabular(style ?? DefaultTextStyle.of(context).style);
    final target = value;
    if (MediaQuery.disableAnimationsOf(context) || duration == Duration.zero) {
      return Text(_text(target), style: textStyle, textAlign: textAlign);
    }
    return Semantics(
      label: _text(target),
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: target.toDouble()),
        duration: duration,
        curve: AppMotion.curve,
        builder: (_, v, _) => Text(
          _text(target is int ? v.round() : v),
          style: textStyle,
          textAlign: textAlign,
        ),
      ),
    );
  }
}
