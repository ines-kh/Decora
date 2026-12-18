/// Configuration lue au moment du build avec --dart-define
/// (aucune clé secrète n'est écrite dans le code source).
///
/// Exemple :
/// flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000 \
///             --dart-define=CLOUDINARY_CLOUD_NAME=moncloud \
///             --dart-define=CLOUDINARY_UPLOAD_PRESET=decora_unsigned
class Env {
  Env._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000', // localhost du PC vu depuis l'émulateur Android
  );

  static const String cloudinaryCloudName =
      String.fromEnvironment('CLOUDINARY_CLOUD_NAME', defaultValue: '');

  static const String cloudinaryUploadPreset =
      String.fromEnvironment('CLOUDINARY_UPLOAD_PRESET', defaultValue: '');
}
