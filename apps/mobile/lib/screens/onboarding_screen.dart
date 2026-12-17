import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../router/app_router.dart';
import '../router/routes.dart';
import '../services/onboarding_store.dart';
import '../widgets/brand_scenes.dart';

class _Slide {
  const _Slide(this.title, this.body);
  final String title;
  final String body;
}

const _slides = <_Slide>[
  _Slide('Your Next Adventure Awaits!',
      'Discover amazing destinations and plan unforgettable journeys.'),
  _Slide('Book with confidence',
      'Verified organizers, transparent pricing in ₹ and secure payments for every departure.'),
  _Slide('Travel together',
      'Join small groups, track your bookings and keep every trip detail in one place.'),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  /// First-launch intro: 0 brand, 1 travel, 2 welcome. A tap skips ahead.
  int _scene = 0;
  late Timer _timer;

  void _next() {
    _timer.cancel();
    setState(() => _scene++);
    if (_scene < 2) _timer = Timer(const Duration(milliseconds: 1200), _next);
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1200), _next);
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    ref.read(onboardingSeenProvider.notifier).state = true;
    unawaited(saveOnboardingSeen());
    context.go(Routes.login);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: brandNavy,
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: _scene < 2
              ? GestureDetector(key: ValueKey(_scene), onTap: _next, child: BrandScene(travel: _scene == 1))
              : _welcome(),
        ),
      );

  Widget _welcome() => Stack(fit: StackFit.expand, children: [
        const Align(alignment: Alignment(0, 0.1), child: FadedPhoto('welcome')),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              spacing: AppSpacing.md,
              children: [
                const BrandMark(size: 88),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _slides.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (_, i) => Align(
                      alignment: Alignment.bottomCenter,
                      child: SingleChildScrollView(
                        child: Column(spacing: AppSpacing.sm, children: [
                          Text(_slides[i].title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                          Text(_slides[i].body,
                              textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16)),
                        ]),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: brandBlue, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(56)),
                    onPressed: _finish,
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Get Started'),
                  ),
                ),
                Row(mainAxisAlignment: MainAxisAlignment.center, spacing: AppSpacing.sm, children: [
                  for (var i = 0; i < _slides.length; i++)
                    AnimatedContainer(
                      duration: AppMotion.normal,
                      width: i == _page ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page ? brandBlue : Colors.white38,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                ]),
              ],
            ),
          ),
        ),
      ]);
}
