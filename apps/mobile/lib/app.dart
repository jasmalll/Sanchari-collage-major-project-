import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import 'router/app_router.dart';
import 'screens/setup_required_screen.dart';

/// Root widget. When [setupError] is set (missing `--dart-define` keys) a
/// setup screen is shown instead of the router, so nothing touches Supabase.
class SanchariApp extends ConsumerWidget {
  const SanchariApp({super.key, this.setupError});

  final String? setupError;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    if (setupError != null) {
      return MaterialApp(
        title: 'Sanchari',
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeMode,
        home: SetupRequiredScreen(message: setupError!),
      );
    }
    return MaterialApp.router(
      title: 'Sanchari',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
