import 'package:flutter/foundation.dart' show kIsWeb;

/// Configuration lue au moment du build avec --dart-define
/// (aucune clé secrète n'est écrite dans le code source).
///
/// Exemple :
/// flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000 \
///             --dart-define=CLOUDINARY_CLOUD_NAME=moncloud \
///             --dart-define=CLOUDINARY_UPLOAD_PRESET=decora_unsigned
///
/// Dans Chrome ou Edge : flutter run -d chrome --dart-define-from-file=config/web.json
class Env {
  Env._();

  static const String _rawApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000', // localhost du PC vu depuis l'émulateur Android
  );

  /// Adresse du backend, adaptée à la plateforme (voir [forPlatform]).
  static String get apiBaseUrl => forPlatform(_rawApiBaseUrl, web: kIsWeb);

  /// Dans un navigateur, `10.0.2.2` (alias de l'émulateur Android) n'existe pas :
  /// on le remplace par `localhost`, qui désigne le PC qui sert la page.
  static String forPlatform(String url, {required bool web}) => web ? url.replaceFirst('10.0.2.2', 'localhost') : url;

  static const String cloudinaryCloudName = String.fromEnvironment('CLOUDINARY_CLOUD_NAME', defaultValue: '');

  static const String cloudinaryUploadPreset = String.fromEnvironment('CLOUDINARY_UPLOAD_PRESET', defaultValue: '');
}
