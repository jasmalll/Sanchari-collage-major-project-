import 'package:flutter_test/flutter_test.dart';
import 'package:sanchari_core/sanchari_core.dart';

void main() {
  group('EnvConfig.validateValues', () {
    test('throws naming every missing Supabase key', () {
      expect(
        () => EnvConfig.validateValues(url: '', anonKey: ' '),
        throwsA(
          isA<EnvConfigException>()
              .having((e) => e.message, 'message', contains('SUPABASE_URL'))
              .having((e) => e.message, 'message', contains('SUPABASE_ANON_KEY')),
        ),
      );
    });

    test('rejects a malformed URL', () {
      expect(
        () => EnvConfig.validateValues(url: 'not-a-url', anonKey: 'k'),
        throwsA(isA<EnvConfigException>()),
      );
    });

    test('accepts valid values', () {
      expect(
        () => EnvConfig.validateValues(
          url: 'https://abc.supabase.co',
          anonKey: 'anon',
        ),
        returnsNormally,
      );
    });
  });
}
