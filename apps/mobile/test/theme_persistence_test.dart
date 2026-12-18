import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_mobile/screens/profile/account_settings_screen.dart';
import 'package:sanchari_mobile/services/theme_store.dart';
import 'package:sanchari_ui/sanchari_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Themed extends ConsumerWidget {
  const _Themed();

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ref.watch(themeModeProvider),
        home: const AccountSettingsScreen(),
      );
}

Widget launch() => ProviderScope(
      overrides: [
        themeModeProvider
            .overrideWith(() => PersistentThemeModeNotifier(_initial)),
      ],
      child: const _Themed(),
    );

ThemeMode _initial = ThemeMode.system;

Future<void> pumpApp(WidgetTester tester) async {
  _initial = await tester.runAsync(loadThemeMode) ?? ThemeMode.system;
  await tester.pumpWidget(launch());
  await tester.pumpAndSettle();
}

Brightness brightness(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(AccountSettingsScreen))).brightness;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('defaults to system when nothing is saved', () async {
    expect(await loadThemeMode(), ThemeMode.system);
  });

  test('saves and loads each mode', () async {
    for (final mode in ThemeMode.values) {
      await saveThemeMode(mode);
      expect(await loadThemeMode(), mode);
    }
  });

  test('ignores an unknown saved value', () async {
    SharedPreferences.setMockInitialValues({themeModePrefKey: 'sepia'});
    expect(await loadThemeMode(), ThemeMode.system);
  });

  test('the notifier saves what the user picks', () async {
    final container = ProviderContainer(overrides: [
      themeModeProvider
          .overrideWith(() => PersistentThemeModeNotifier(ThemeMode.system)),
    ]);
    addTearDown(container.dispose);
    container.read(themeModeProvider.notifier).set(ThemeMode.dark);
    expect(container.read(themeModeProvider), ThemeMode.dark);
    await Future<void>.delayed(Duration.zero);
    expect((await SharedPreferences.getInstance()).getString(themeModePrefKey),
        'dark');
    container.read(themeModeProvider.notifier).toggle(Brightness.dark);
    expect(container.read(themeModeProvider), ThemeMode.light);
    await Future<void>.delayed(Duration.zero);
    expect((await SharedPreferences.getInstance()).getString(themeModePrefKey),
        'light');
  });

  testWidgets('the Light / Dark / System toggle persists across a restart',
      (tester) async {
    await pumpApp(tester);
    expect(brightness(tester), Brightness.light);

    await tester.tap(find.text('Dark'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(brightness(tester), Brightness.dark);

    // Restart: a fresh ProviderScope that loads what was saved.
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester);
    expect(brightness(tester), Brightness.dark);
    final selected = tester
        .widget<SegmentedButton<ThemeMode>>(find.byType(SegmentedButton<ThemeMode>))
        .selected;
    expect(selected, {ThemeMode.dark});

    await tester.tap(find.text('Light'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester);
    expect(brightness(tester), Brightness.light);
  });
}
