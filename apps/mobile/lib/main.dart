import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import 'app.dart';
import 'router/app_router.dart';
import 'services/onboarding_store.dart';
import 'services/theme_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? setupError;
  try {
    await SupabaseService.initialize();
  } on EnvConfigException catch (e) {
    setupError = e.message;
  } catch (e) {
    setupError = 'Could not initialise Supabase: $e';
  }

  final seen = await loadOnboardingSeen();
  final themeMode = await loadThemeMode();
  runApp(ProviderScope(
    overrides: [
      onboardingSeenProvider.overrideWith((ref) => seen),
      themeModeProvider
          .overrideWith(() => PersistentThemeModeNotifier(themeMode)),
    ],
    child: SanchariApp(setupError: setupError),
  ));
}
