import 'package:material_ui/material_ui.dart';

const brandNavy = Color(0xFF041230);
const brandBlue = Color(0xFF1476FF);
const _sky = Color(0xFF38BDF8);

/// Photo that dissolves into the navy background at its top and bottom.
class FadedPhoto extends StatelessWidget {
  const FadedPhoto(this.name, {super.key, this.opacity = 1});
  final String name;
  final double opacity;

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: opacity,
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (r) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black, Colors.black, Colors.transparent],
            stops: [0, 0.25, 0.8, 1],
          ).createShader(r),
          child: Image.asset('assets/splash/$name.jpg', fit: BoxFit.cover, width: double.infinity),
        ),
      );
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 160});
  final double size;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 700),
        builder: (_, v, child) => Opacity(opacity: v, child: child),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Image.asset('assets/splash/logo.png', width: size),
          Text('Sanchari',
              style: TextStyle(color: Colors.white, fontSize: size / 4, fontWeight: FontWeight.w800, fontStyle: FontStyle.italic)),
          const Text('Travel Smart • Explore More', style: TextStyle(color: Colors.white70, letterSpacing: 1)),
        ]),
      );
}

/// First scene (brand), or with [travel] the airplane-window loading scene.
class BrandScene extends StatefulWidget {
  const BrandScene({super.key, this.travel = false});
  final bool travel;

  @override
  State<BrandScene> createState() => _BrandSceneState();
}

class _BrandSceneState extends State<BrandScene> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _c.stop() : _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final travel = widget.travel;
    return ColoredBox(
      color: brandNavy,
      child: Stack(fit: StackFit.expand, children: [
        if (travel)
          const Center(child: FadedPhoto('sky'))
        else ...const [
          Align(alignment: Alignment.topCenter, child: FadedPhoto('map', opacity: 0.5)),
          Align(alignment: Alignment.bottomCenter, child: FadedPhoto('skyline')),
        ],
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(children: [
              if (!travel) const Spacer(),
              BrandMark(size: travel ? 120 : 180),
              const Spacer(),
              if (travel)
                const Text('Plan Your Journey with Sanchari',
                    textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 24, fontStyle: FontStyle.italic)),
              const SizedBox(height: 16),
              if (travel)
                AnimatedBuilder(
                  animation: _c,
                  builder: (_, child) => Align(alignment: Alignment(_c.value * 2 - 1, 0), child: child),
                  child: const RotatedBox(quarterTurns: 1, child: Icon(Icons.flight, color: Colors.white)),
                ),
              const LinearProgressIndicator(color: _sky, backgroundColor: Colors.white24, semanticsLabel: 'Loading'),
            ]),
          ),
        ),
      ]),
    );
  }
}
