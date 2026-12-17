import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanchari_core/sanchari_core.dart';

import 'app.dart';
import 'router/app_router.dart';
import 'services/onboarding_store.dart';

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
  runApp(ProviderScope(
    overrides: [onboardingSeenProvider.overrideWith((ref) => seen)],
    child: SanchariApp(setupError: setupError),
  ));
}
