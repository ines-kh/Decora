import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/errors/app_exception.dart';
import '../../models/app_user.dart';
import '../interfaces/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final GoogleSignIn _google;
  bool _googleInitialized = false;

  FirebaseAuthRepository({FirebaseAuth? auth, FirebaseFirestore? db, GoogleSignIn? google})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance,
        _google = google ?? GoogleSignIn.instance;

  AppUser? _map(User? user) {
    if (user == null) return null;
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
      photoUrl: user.photoURL,
      emailVerified: user.emailVerified,
      isGoogleAccount: user.providerData.any((p) => p.providerId == 'google.com'),
    );
  }

  @override
  Stream<AppUser?> authStateChanges() => _auth.userChanges().map(_map);

  @override
  AppUser? get currentUser => _map(_auth.currentUser);

  /// Crée / met à jour le document de profil users/{uid}.
  Future<void> _saveProfile(User user, {String? name}) {
    return _db.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'email': user.email,
      'displayName': name ?? user.displayName ?? '',
      'photoUrl': user.photoURL,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> signUp({required String name, required String email, required String password}) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
      final user = cred.user!;
      await user.updateDisplayName(name.trim());
      await user.sendEmailVerification();
      await _saveProfile(user, name: name.trim());
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        // Dans un navigateur, on passe par la fenêtre de connexion Google de Firebase.
        final cred = await _auth.signInWithPopup(GoogleAuthProvider());
        if (cred.user != null) await _saveProfile(cred.user!);
        return;
      }
      if (!_googleInitialized) {
        await _google.initialize();
        _googleInitialized = true;
      }
      final account = await _google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw const AppException('Impossible de récupérer le jeton Google.');
      final cred = await _auth.signInWithCredential(GoogleAuthProvider.credential(idToken: idToken));
      if (cred.user != null) await _saveProfile(cred.user!);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AppException('Connexion Google annulée.', code: 'canceled');
      }
      throw AppException('Connexion Google impossible : ${e.description ?? e.code.name}');
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.setLanguageCode('fr');
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    try {
      await _auth.setLanguageCode('fr');
      await _auth.currentUser?.sendEmailVerification();
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<bool> reloadAndCheckEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    final refreshed = _auth.currentUser;
    if (refreshed?.emailVerified ?? false) {
      // Rafraîchit le token pour que les règles Firestore voient email_verified = true.
      await refreshed!.getIdToken(true);
      return true;
    }
    return false;
  }

  @override
  Future<String?> getIdToken() async => _auth.currentUser?.getIdToken();

  @override
  Future<void> signOut() async {
    if (_googleInitialized) {
      await _google.signOut();
    }
    await _auth.signOut();
  }
}
