import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

/// Préférences de l'utilisateur gardées sur l'appareil.
class AppPrefs {
  static const _key = 'notifications_enabled';

  /// Messages de confirmation affichés en bas de l'écran (les erreurs restent toujours visibles).
  static final notifications = ValueNotifier<bool>(true);

  static const _darkKey = 'dark_theme';

  /// Thème sombre choisi dans les paramètres.
  static final darkTheme = ValueNotifier<bool>(false);

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    notifications.value = prefs.getBool(_key) ?? true;
    _applyDark(prefs.getBool(_darkKey) ?? false);
  }

  static void _applyDark(bool enabled) {
    AppColors.dark = enabled;
    darkTheme.value = enabled;
  }

  static Future<void> setDarkTheme(bool enabled) async {
    _applyDark(enabled);
    await (await SharedPreferences.getInstance()).setBool(_darkKey, enabled);
  }

  static Future<void> setNotifications(bool enabled) async {
    notifications.value = enabled;
    await (await SharedPreferences.getInstance()).setBool(_key, enabled);
  }
}
