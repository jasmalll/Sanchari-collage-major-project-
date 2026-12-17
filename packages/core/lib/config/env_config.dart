/// Build-time configuration, supplied with `--dart-define` (never committed).
///
/// ```
/// flutter run \
///   --dart-define=SUPABASE_URL=https://xyz.supabase.co \
///   --dart-define=SUPABASE_ANON_KEY=... \
///   --dart-define=RAZORPAY_KEY_ID=rzp_test_... \
///   --dart-define=MAPS_API_KEY=...
/// ```
///
/// Only public/client-safe values belong here. The Supabase `service_role`
/// key and Razorpay `key_secret` must never be defined in client builds.
class EnvConfig {
  const EnvConfig._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String razorpayKeyId = String.fromEnvironment('RAZORPAY_KEY_ID');
  static const String mapsApiKey = String.fromEnvironment('MAPS_API_KEY');

  /// Throws [EnvConfigException] when a required Supabase value is missing.
  static void validate() {
    validateValues(url: supabaseUrl, anonKey: supabaseAnonKey);
  }

  /// Pure validation, exposed so it can be unit-tested with arbitrary values.
  static void validateValues({required String url, required String anonKey}) {
    final missing = <String>[
      if (url.trim().isEmpty) 'SUPABASE_URL',
      if (anonKey.trim().isEmpty) 'SUPABASE_ANON_KEY',
    ];
    if (missing.isNotEmpty) {
      throw EnvConfigException(
        'Missing required configuration: ${missing.join(', ')}. '
        'Pass each with --dart-define=NAME=value (see .env.example).',
      );
    }
    final uri = Uri.tryParse(url.trim());
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw const EnvConfigException(
        'SUPABASE_URL is not a valid absolute URL '
        '(expected e.g. https://<project>.supabase.co).',
      );
    }
  }

  /// Name of the payment Edge Function. Empty means local simulation.
  static const String paymentFunction =
      String.fromEnvironment('PAYMENT_FUNCTION');

  static bool get hasRazorpay => razorpayKeyId.isNotEmpty;
  static bool get hasMaps => mapsApiKey.isNotEmpty;
}

class EnvConfigException implements Exception {
  const EnvConfigException(this.message);
  final String message;

  @override
  String toString() => 'EnvConfigException: $message';
}
