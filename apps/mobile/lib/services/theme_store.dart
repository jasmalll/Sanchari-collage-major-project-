import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_ui/sanchari_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const themeModePrefKey = 'theme_mode';

ThemeMode _parse(String? value) => ThemeMode.values.firstWhere(
      (m) => m.name == value,
      orElse: () => ThemeMode.system,
    );

/// The saved Light / Dark / System choice; [ThemeMode.system] if none.
Future<ThemeMode> loadThemeMode() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return _parse(prefs.getString(themeModePrefKey));
  } catch (e) {
    debugPrint('Theme preference unavailable: $e');
    return ThemeMode.system;
  }
}

Future<void> saveThemeMode(ThemeMode mode) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(themeModePrefKey, mode.name);
  } catch (e) {
    debugPrint('Theme preference not saved: $e');
  }
}

/// A [ThemeModeNotifier] that starts from the saved choice and saves changes.
class PersistentThemeModeNotifier extends ThemeModeNotifier {
  PersistentThemeModeNotifier(this._initial);

  final ThemeMode _initial;

  @override
  ThemeMode build() => _initial;

  @override
  void set(ThemeMode mode) {
    super.set(mode);
    saveThemeMode(mode);
  }
}
