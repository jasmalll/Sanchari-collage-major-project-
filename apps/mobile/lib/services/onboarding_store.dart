import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _key = 'onboarding_seen';

Future<bool> loadOnboardingSeen() async {
  try {
    return (await SharedPreferences.getInstance()).getBool(_key) ?? false;
  } catch (e) {
    debugPrint('Onboarding preference unavailable: $e');
    return false;
  }
}

Future<void> saveOnboardingSeen() async {
  try {
    await (await SharedPreferences.getInstance()).setBool(_key, true);
  } catch (e) {
    debugPrint('Onboarding preference not saved: $e');
  }
}
