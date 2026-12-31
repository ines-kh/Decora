import '../core/errors/app_exception.dart';
import '../models/app_user.dart';
import '../repositories/interfaces/auth_repository.dart';
import 'base_viewmodel.dart';

class AuthViewModel extends BaseViewModel {
  final AuthRepository _repo;

  AuthViewModel(this._repo);

  Future<bool> signIn(String email, String password) => runBusy(() => _repo.signIn(email: email, password: password));

  Future<bool> signUp(String name, String email, String password, {UserRole role = UserRole.client}) =>
      runBusy(() => _repo.signUp(name: name, email: email, password: password, role: role));

  Future<bool> signInWithGoogle() async {
    final ok = await runBusy(_repo.signInWithGoogle);
    // Une annulation par l'utilisateur n'est pas une vraie erreur.
    if (!ok && errorMessage == const AppException('Connexion Google annulée.').message) {
      clearError();
    }
    return ok;
  }

  Future<bool> sendPasswordReset(String email) => runBusy(() => _repo.sendPasswordResetEmail(email));

  Future<bool> resendVerification() => runBusy(_repo.sendEmailVerification);

  Future<bool> checkEmailVerified() => _repo.reloadAndCheckEmailVerified();

  Future<void> signOut() => _repo.signOut();
}
