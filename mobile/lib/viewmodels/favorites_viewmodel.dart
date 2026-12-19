import 'dart:async';

import '../core/errors/app_exception.dart';
import '../repositories/interfaces/auth_repository.dart';
import '../repositories/interfaces/favorites_repository.dart';
import 'base_viewmodel.dart';

/// Cœurs « favoris », synchronisés en temps réel avec Firestore.
class FavoritesViewModel extends BaseViewModel {
  final FavoritesRepository _favorites;
  final AuthRepository _auth;
  StreamSubscription<Set<String>>? _sub;
  Set<String> _ids = {};

  FavoritesViewModel(this._favorites, this._auth) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    _sub = _favorites.watch(uid).listen((ids) {
      _ids = ids;
      safeNotify();
    }, onError: (Object e) => setError(AppException.from(e).message));
  }

  static String inspirationKey(String id) => 'insp-$id';
  static String catalogKey(int id) => 'meuble-$id';

  int get count => _ids.length;

  bool isFavorite(String key) => _ids.contains(key);

  /// Retourne false si l'enregistrement a échoué.
  Future<bool> toggle(String key) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;
    try {
      await _favorites.setFavorite(uid, key, !isFavorite(key));
      return true;
    } catch (e) {
      setError(AppException.from(e).message);
      return false;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
