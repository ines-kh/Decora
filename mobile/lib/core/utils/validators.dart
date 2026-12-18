/// Validateurs de formulaires réutilisables (retournent null si valide).
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  static String? required(String? value, {String field = 'Ce champ'}) {
    if (value == null || value.trim().isEmpty) return '$field est obligatoire.';
    return null;
  }

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Le nom est obligatoire.';
    if (v.length < 2) return 'Le nom doit contenir au moins 2 caractères.';
    if (v.length > 40) return 'Le nom ne doit pas dépasser 40 caractères.';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return "L'email est obligatoire.";
    if (!_emailRegex.hasMatch(v)) return "Format d'email invalide (ex. nom@mail.com).";
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Le mot de passe est obligatoire.';
    if (v.length < 8) return 'Mot de passe trop court (8 caractères minimum).';
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) {
      return 'Le mot de passe doit contenir au moins une lettre et un chiffre.';
    }
    return null;
  }

  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return 'Le mot de passe est obligatoire.';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Confirme ton mot de passe.';
    if (value != original) return 'Les mots de passe ne correspondent pas.';
    return null;
  }

  static String? positiveNumber(String? value, {String field = 'La valeur', double max = 1000000}) {
    final v = value?.trim().replaceAll(',', '.') ?? '';
    if (v.isEmpty) return '$field est obligatoire.';
    final n = double.tryParse(v);
    if (n == null) return '$field doit être un nombre.';
    if (n <= 0) return '$field doit être supérieur à 0.';
    if (n > max) return '$field est trop grand (max ${max.toStringAsFixed(0)}).';
    return null;
  }

  /// Force du mot de passe entre 0 et 1 (pour l'indicateur visuel).
  static double passwordStrength(String value) {
    var score = 0.0;
    if (value.length >= 8) score += 0.25;
    if (value.length >= 12) score += 0.15;
    if (RegExp(r'[A-Z]').hasMatch(value)) score += 0.2;
    if (RegExp(r'\d').hasMatch(value)) score += 0.2;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(value)) score += 0.2;
    return score.clamp(0, 1);
  }
}
