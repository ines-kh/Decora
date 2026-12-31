import '../../models/app_user.dart';

/// Contrat d'authentification : la couche UI ne connaît que cette interface.
abstract class AuthRepository {
  /// Émet l'utilisateur à chaque connexion / déconnexion (session persistante).
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    UserRole role = UserRole.client,
  });

  Future<void> signIn({required String email, required String password});

  Future<void> signInWithGoogle();

  Future<void> sendPasswordResetEmail(String email);

  Future<void> sendEmailVerification();

  /// Recharge l'utilisateur depuis Firebase et indique si l'email est vérifié.
  Future<bool> reloadAndCheckEmailVerified();

  /// Rôle du compte connecté (client par défaut, vendeur si choisi à l'inscription).
  Future<UserRole> fetchRole();

  Future<String?> getIdToken();

  Future<void> signOut();
}
