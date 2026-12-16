import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env_config.dart';

/// Thin wrapper around Supabase bootstrap.
class SupabaseService {
  const SupabaseService._();

  static bool _initialized = false;

  /// Validates [EnvConfig] and initialises Supabase. Safe to call once from
  /// `main()` before `runApp`. Throws [EnvConfigException] on bad config.
  static Future<void> initialize() async {
    if (_initialized) return;
    EnvConfig.validate();
    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      publishableKey: EnvConfig.supabaseAnonKey,
    );
    _initialized = true;
  }
}

/// The shared [SupabaseClient]. Requires [SupabaseService.initialize] first.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

/// Emits every auth state change (sign in/out, token refresh, ...).
final authStateChangesProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(supabaseClientProvider).auth.onAuthStateChange;
});
