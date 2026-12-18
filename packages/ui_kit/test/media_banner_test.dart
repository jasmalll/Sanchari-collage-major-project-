import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

Future<void> pump(WidgetTester t, Widget child, {ThemeData? theme}) =>
    t.pumpWidget(MaterialApp(
      theme: theme ?? AppTheme.light(),
      home: Scaffold(body: SizedBox(width: 200, height: 120, child: child)),
    ));

void main() {
  testWidgets('cover image falls back for null and empty urls', (t) async {
    for (final url in <String?>[null, '']) {
      await pump(t, SanchariCoverImage(url: url));
      expect(find.byKey(const ValueKey('cover-fallback')), findsOneWidget);
      expect(find.byIcon(Icons.landscape_outlined), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    }
  });

  testWidgets('cover image falls back when the image fails to load',
      (t) async {
    await pump(t, const SanchariCoverImage(url: 'https://example.invalid/x.jpg'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('cover-fallback')), findsOneWidget);
  });

  testWidgets('banner shows label and message in light and dark', (t) async {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      await pump(
        t,
        const SanchariInfoBanner(
          icon: Icons.science_outlined,
          label: 'Sandbox / Test Mode',
          message: 'No real money is charged.',
        ),
        theme: theme,
      );
      expect(find.text('Sandbox / Test Mode'), findsOneWidget);
      expect(find.text('No real money is charged.'), findsOneWidget);
      expect(find.byIcon(Icons.science_outlined), findsOneWidget);
    }
  });

  testWidgets('banner can show progress instead of an icon', (t) async {
    await pump(t, const SanchariInfoBanner(label: 'Processing', showProgress: true));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsNothing);
  });

  testWidgets('dashed divider renders one pixel tall', (t) async {
    await pump(t, const Center(child: SanchariDashedDivider()));
    expect(t.getSize(find.byType(SanchariDashedDivider)).height, 1);
  });

  test('toggle goes through set so subclasses can persist', () {
    final modes = <ThemeMode>[];
    final notifier = _Recording(modes);
    notifier.toggle(Brightness.dark);
    notifier.toggle(Brightness.light);
    expect(modes, [ThemeMode.light, ThemeMode.dark]);
  });
}

class _Recording extends ThemeModeNotifier {
  _Recording(this.modes);

  final List<ThemeMode> modes;

  @override
  void set(ThemeMode mode) => modes.add(mode);
}
