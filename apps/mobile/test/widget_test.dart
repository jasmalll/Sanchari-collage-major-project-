import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_mobile/main.dart';

void main() {
  testWidgets('preview renders and toggles theme', (t) async {
    await t.pumpWidget(const ProviderScope(child: MyApp()));
    Brightness current() => Theme.of(t.element(find.text('Sanchari UI Kit'))).brightness;
    final before = current();
    await t.tap(find.byTooltip('Toggle theme'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(current(), isNot(before));
  });
}
