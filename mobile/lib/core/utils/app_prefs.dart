import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Préférences de l'utilisateur gardées sur l'appareil.
class AppPrefs {
  static const _key = 'notifications_enabled';

  /// Messages de confirmation affichés en bas de l'écran (les erreurs restent toujours visibles).
  static final notifications = ValueNotifier<bool>(true);

  static Future<void> load() async =>
      notifications.value = (await SharedPreferences.getInstance()).getBool(_key) ?? true;

  static Future<void> setNotifications(bool enabled) async {
    notifications.value = enabled;
    await (await SharedPreferences.getInstance()).setBool(_key, enabled);
  }
}
