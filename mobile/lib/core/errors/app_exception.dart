import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Exception métier avec un message compréhensible pour l'utilisateur.
class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  @override
  String toString() => message;

  /// Convertit n'importe quelle erreur technique en message en français.
  factory AppException.from(Object error) {
    if (error is AppException) return error;
    if (error is FirebaseAuthException) return AppException(_authMessage(error.code), code: error.code);
    if (error is FirebaseException) return AppException(_firestoreMessage(error.code), code: error.code);
    if (error is DioException) return AppException(_dioMessage(error), code: 'network');
    return const AppException('Une erreur inattendue est survenue. Réessaie.');
  }

  static String _authMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Cet email est déjà utilisé par un autre compte.';
      case 'invalid-email':
        return "L'adresse email n'est pas valide.";
      case 'weak-password':
        return 'Mot de passe trop court (8 caractères minimum).';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email ou mot de passe incorrect.';
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
        return 'Connexion Google annulée.';
      case 'user-disabled':
        return 'Ce compte a été désactivé.';
      case 'too-many-requests':
        return 'Trop de tentatives. Réessaie dans quelques minutes.';
      case 'network-request-failed':
        return 'Pas de connexion internet.';
      case 'account-exists-with-different-credential':
        return 'Un compte existe déjà avec cet email via une autre méthode de connexion.';
      case 'requires-recent-login':
        return 'Pour des raisons de sécurité, reconnecte-toi puis réessaie.';
      default:
        return "Erreur d'authentification ($code).";
    }
  }

  static String _firestoreMessage(String code) {
    switch (code) {
      case 'permission-denied':
        return "Accès refusé : tu n'as pas les droits sur ces données.";
      case 'unavailable':
        return 'Service indisponible. Vérifie ta connexion internet.';
      case 'not-found':
        return 'Élément introuvable.';
      default:
        return 'Erreur de base de données ($code).';
    }
  }

  static String _dioMessage(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return 'Le serveur met trop de temps à répondre.';
      case DioExceptionType.connectionError:
        return 'Impossible de joindre le serveur. Vérifie ta connexion.';
      case DioExceptionType.badResponse:
        final data = e.response?.data;
        if (data is Map && data['message'] is String) return data['message'] as String;
        return 'Erreur serveur (${e.response?.statusCode}).';
      default:
        return 'Erreur réseau. Réessaie.';
    }
  }
}
