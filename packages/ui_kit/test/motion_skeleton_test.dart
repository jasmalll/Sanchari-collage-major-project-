import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

// Built once: a fresh ThemeData per pump would start a theme animation.
final _light = AppTheme.light();
final _dark = AppTheme.dark();

Widget host(Widget child, {bool reduceMotion = false, ThemeData? theme}) =>
    MaterialApp(
      theme: theme ?? _light,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: app!,
      ),
      home: Scaffold(body: child),
    );

double opacityOf(WidgetTester t, Finder inside) => t
    .widget<FadeTransition>(find
        .descendant(of: inside, matching: find.byType(FadeTransition))
        .first)
    .opacity
    .value;

void main() {
  group('SanchariFadeSlideIn', () {
    testWidgets('fades in and settles at full opacity', (t) async {
      await t.pumpWidget(host(const SanchariFadeSlideIn(child: Text('Card'))));
      final finder = find.byType(SanchariFadeSlideIn);
      expect(opacityOf(t, finder), lessThan(1));
      await t.pumpAndSettle();
      expect(opacityOf(t, finder), 1);
      expect(find.text('Card'), findsOneWidget);
    });

    testWidgets('a later index starts later', (t) async {
      await t.pumpWidget(host(const Column(children: [
        SanchariFadeSlideIn(key: ValueKey('a'), child: Text('A')),
        SanchariFadeSlideIn(key: ValueKey('b'), index: 5, child: Text('B')),
      ])));
      await t.pump(const Duration(milliseconds: 150));
      final a = opacityOf(t, find.byKey(const ValueKey('a')));
      final b = opacityOf(t, find.byKey(const ValueKey('b')));
      expect(a, greaterThan(b));
      await t.pumpAndSettle();
    });

    testWidgets('shows the child at once with reduced motion', (t) async {
      await t.pumpWidget(host(
        const SanchariFadeSlideIn(index: 4, child: Text('Card')),
        reduceMotion: true,
      ));
      expect(opacityOf(t, find.byType(SanchariFadeSlideIn)), 1);
      expect(t.hasRunningAnimations, isFalse);
    });

    testWidgets('stagger wraps every child in order', (t) async {
      final list = SanchariFadeSlideIn.stagger(const [Text('1'), Text('2')]);
      expect(list, hasLength(2));
      expect((list[1] as SanchariFadeSlideIn).index, 1);
      await t.pumpWidget(host(Column(children: list)));
      await t.pumpAndSettle();
      expect(find.text('2'), findsOneWidget);
    });
  });

  group('SanchariCountUpText', () {
    testWidgets('counts up to the formatted value', (t) async {
      await t.pumpWidget(host(
        const SanchariCountUpText(value: 2095, format: formatInr),
      ));
      await t.pump(const Duration(milliseconds: 100));
      expect(find.text('₹2,095'), findsNothing);
      await t.pumpAndSettle();
      expect(find.text('₹2,095'), findsOneWidget);
    });

    testWidgets('is instant with reduced motion', (t) async {
      await t.pumpWidget(host(
        const SanchariCountUpText(value: 12, format: null),
        reduceMotion: true,
      ));
      expect(find.text('12'), findsOneWidget);
      expect(t.hasRunningAnimations, isFalse);
    });

    testWidgets('uses tabular figures', (t) async {
      await t.pumpWidget(host(
        const SanchariCountUpText(value: 7),
        reduceMotion: true,
      ));
      final style = t.widget<Text>(find.text('7')).style;
      expect(style?.fontFeatures, contains(const FontFeature.tabularFigures()));
    });
  });

  group('skeletons', () {
    testWidgets('shimmer animates normally and stops with reduced motion',
        (t) async {
      await t.pumpWidget(host(const SanchariShimmerSkeleton.tripCards(count: 1)));
      expect(t.hasRunningAnimations, isTrue);
      expect(find.byType(ShaderMask), findsWidgets);
      expect(find.byType(SanchariTripCardSkeleton), findsOneWidget);

      await t.pumpWidget(host(
        const SanchariShimmerSkeleton.tripCards(count: 1),
        reduceMotion: true,
      ));
      await t.pump();
      expect(t.hasRunningAnimations, isFalse);
      expect(find.byType(SanchariTripCardSkeleton), findsOneWidget);
    });

    testWidgets('every shape lays out without overflow', (t) async {
      t.view
        ..physicalSize = const Size(320, 480)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      const shapes = <Widget>[
        SanchariShimmerSkeleton.card(),
        SanchariShimmerSkeleton.list(),
        SanchariShimmerSkeleton.tripCards(),
        SanchariShimmerSkeleton.tiles(),
        SanchariShimmerSkeleton.detail(),
        SanchariShimmerSkeleton.profile(),
      ];
      for (final shape in shapes) {
        await t.pumpWidget(host(shape));
        expect(t.takeException(), isNull);
      }
    });

    for (final theme in [_light, _dark]) {
      testWidgets('boxes use the ${theme.brightness.name} skeleton tone',
          (t) async {
        await t.pumpWidget(host(
          const SanchariShimmer(child: SanchariSkeletonBox(height: 20)),
          reduceMotion: true,
          theme: theme,
        ));
        final box = t.widget<Container>(find.descendant(
            of: find.byType(SanchariSkeletonBox),
            matching: find.byType(Container)));
        final color = (box.decoration! as BoxDecoration).color;
        expect(
          color,
          theme.brightness == Brightness.dark
              ? AppColors.skeletonDark
              : AppColors.skeleton,
        );
        // Dark skeletons must stay dark: no white flash on dark surfaces.
        if (theme.brightness == Brightness.dark) {
          expect(color!.computeLuminance(), lessThan(0.1));
        }
      });
    }

    testWidgets('announces itself as loading', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(host(const SanchariShimmerSkeleton.tiles()));
      expect(find.bySemanticsLabel('Loading content'), findsOneWidget);
      handle.dispose();
    });
  });

  group('contrast tokens', () {
    double ratio(Color a, Color b) {
      final la = a.computeLuminance(), lb = b.computeLuminance();
      final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
      return (hi + 0.05) / (lo + 0.05);
    }

    test('muted text reaches 4.5:1 on every light surface', () {
      for (final bg in const [AppColors.background, Color(0xFFF5F9FF)]) {
        expect(ratio(AppColors.muted, bg), greaterThanOrEqualTo(4.5));
        expect(ratio(AppColors.text, bg), greaterThanOrEqualTo(7));
      }
    });

    test('muted and body text reach 4.5:1 on every dark surface', () {
      for (final bg in const [AppColors.backgroundDark, AppColors.surfaceDark]) {
        expect(ratio(AppColors.mutedDark, bg), greaterThanOrEqualTo(4.5));
        expect(ratio(AppColors.textDark, bg), greaterThanOrEqualTo(7));
      }
    });
  });
}
