import 'package:decora/core/theme/app_theme.dart';
import 'package:decora/core/utils/app_prefs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('le thème sombre est appliqué, mémorisé puis relu au démarrage', () async {
    SharedPreferences.setMockInitialValues({});
    final lightText = AppColors.night;

    await AppPrefs.setDarkTheme(true);
    expect(AppColors.dark, isTrue);
    expect(AppColors.night, isNot(lightText), reason: 'le texte devient clair');
    expect(AppColors.background.computeLuminance(), lessThan(0.1));

    AppColors.dark = false;
    await AppPrefs.load();
    expect(AppColors.dark, isTrue, reason: 'choix relu depuis l\'appareil');

    await AppPrefs.setDarkTheme(false);
    expect(AppColors.background.computeLuminance(), greaterThan(0.8));
    expect(AppColors.surface, Colors.white);
  });
}
