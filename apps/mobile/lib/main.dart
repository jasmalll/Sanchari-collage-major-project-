import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanchari_core/sanchari_core.dart';

import 'app.dart';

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

  runApp(ProviderScope(child: SanchariApp(setupError: setupError)));
}
