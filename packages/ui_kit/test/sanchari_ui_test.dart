import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

Future<void> pump(WidgetTester t, Widget child, {ThemeData? theme}) => t.pumpWidget(
      MaterialApp(theme: theme ?? AppTheme.light(), home: Scaffold(body: child)),
    );

void main() {
  for (final theme in [AppTheme.light(), AppTheme.dark()]) {
    testWidgets('renders ${theme.brightness.name} theme', (t) async {
      await pump(t, const SanchariStatusBadge('in_review'), theme: theme);
      final context = t.element(find.text('In review'));
      expect(Theme.of(context).brightness, theme.brightness);
      expect(t.widget<Text>(find.text('In review')).style?.color, SanchariStatusBadge.colorFor('in_review', theme.brightness));
    });
  }

  testWidgets('loading and disabled buttons cannot be pressed', (t) async {
    var taps = 0;
    await pump(t, SanchariPrimaryButton(label: 'Pay', isLoading: true, onPressed: () => taps++));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await t.tap(find.text('Pay'));
    expect(taps, 0);
    await pump(t, const SanchariPrimaryButton(label: 'Pay', onPressed: null));
    expect(t.widget<ElevatedButton>(find.byType(ElevatedButton)).enabled, isFalse);
    expect(t.getSize(find.byType(ElevatedButton)).height, greaterThanOrEqualTo(48));
  });

  testWidgets('empty state shows its action', (t) async {
    var taps = 0;
    await pump(t, SanchariEmptyState(icon: Icons.luggage, title: 'None', subtitle: 'Sub', actionLabel: 'Add', onAction: () => taps++));
    await t.tap(find.text('Add'));
    expect(taps, 1);
  });

  testWidgets('error state retries', (t) async {
    var taps = 0;
    await pump(t, SanchariErrorState(message: 'Failed', onRetry: () => taps++));
    await t.tap(find.text('Retry'));
    expect(find.text('Failed'), findsOneWidget);
    expect(taps, 1);
  });

  testWidgets('scaffold switches at 768', (t) async {
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    for (final (width, wide) in [(767.0, false), (768.0, true)]) {
      t.view.physicalSize = Size(width, 800);
      await t.pumpWidget(MaterialApp(
        home: SanchariResponsiveScaffold(
          destinations: const [
            SanchariDestination(icon: Icons.home, label: 'Home'),
            SanchariDestination(icon: Icons.person, label: 'Me'),
          ],
          selectedIndex: 0,
          onSelected: (_) {},
          body: const SizedBox(),
        ),
      ));
      expect(find.byType(NavigationRail), wide ? findsOneWidget : findsNothing);
      expect(find.byType(NavigationBar), wide ? findsNothing : findsOneWidget);
    }
  });
}
