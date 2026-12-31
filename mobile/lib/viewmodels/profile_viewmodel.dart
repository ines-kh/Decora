import 'dart:async';

import 'package:cross_file/cross_file.dart';

import '../models/app_user.dart';
import '../repositories/interfaces/auth_repository.dart';
import '../repositories/interfaces/profile_repository.dart';
import 'base_viewmodel.dart';

class ProfileViewModel extends BaseViewModel {
  final ProfileRepository _profile;
  final AuthRepository _auth;
  StreamSubscription<AppUser?>? _sub;

  AppUser? user;
  bool uploadingPhoto = false;

  ProfileViewModel(this._profile, this._auth) {
    user = _auth.currentUser;
    _sub = _profile
        .watchProfile(user!.uid)
        .listen(
          (p) {
            if (p == null) return;
            // On garde les infos d'auth (email vérifié, Google) et on prend nom/photo de Firestore.
            user = user!.copyWith(
              displayName: p.displayName.isNotEmpty ? p.displayName : user!.displayName,
              photoUrl: p.photoUrl ?? user!.photoUrl,
              role: p.role,
            );
            safeNotify();
          },
          onError: (Object _) {
            // À la déconnexion, Firestore refuse l'accès au profil : rien à afficher.
          },
        );
  }

  Future<bool> updateName(String name) => runBusy(() => _profile.updateDisplayName(user!.uid, name));

  Future<bool> updatePhoto(XFile file) async {
    uploadingPhoto = true;
    safeNotify();
    final ok = await runBusy(() async {
      final url = await _profile.updatePhoto(user!.uid, file);
      user = user!.copyWith(photoUrl: url);
    });
    uploadingPhoto = false;
    safeNotify();
    return ok;
  }

  /// Envoie l'email qui permet de choisir un nouveau mot de passe.
  Future<bool> sendPasswordReset() => runBusy(() => _auth.sendPasswordResetEmail(user!.email));

  Future<void> signOut() => _auth.signOut();

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
