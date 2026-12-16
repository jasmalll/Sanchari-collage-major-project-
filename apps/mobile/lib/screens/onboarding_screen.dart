import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../router/app_router.dart';
import '../router/routes.dart';

class _Slide {
  const _Slide(this.icon, this.title, this.body);
  final IconData icon;
  final String title;
  final String body;
}

const _slides = <_Slide>[
  _Slide(Icons.travel_explore, 'Discover journeys',
      'Browse curated group trips across India, from misty hill stations to high mountain passes.'),
  _Slide(Icons.verified_user_outlined, 'Book with confidence',
      'Verified organizers, transparent pricing in ₹ and secure payments for every departure.'),
  _Slide(Icons.groups_outlined, 'Travel together',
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

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    ref.read(onboardingSeenProvider.notifier).state = true;
    context.go(Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final last = _page == _slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: SanchariGhostButton(label: 'Skip', onPressed: _finish),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) {
                  final s = _slides[i];
                  return Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: AppSpacing.md,
                      children: [
                        ExcludeSemantics(
                          child: Icon(s.icon, size: 96, color: theme.colorScheme.primary),
                        ),
                        Text(s.title, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
                        Text(s.body, style: theme.textTheme.bodyLarge, textAlign: TextAlign.center),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppSpacing.sm,
              children: [
                for (var i = 0; i < _slides.length; i++)
                  AnimatedContainer(
                    duration: AppMotion.normal,
                    width: i == _page ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _page ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: SizedBox(
                width: double.infinity,
                child: SanchariPrimaryButton(
                  label: last ? 'Get Started' : 'Next',
                  onPressed: last
                      ? _finish
                      : () => _controller.nextPage(duration: AppMotion.normal, curve: AppMotion.curve),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
