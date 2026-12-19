import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/errors/app_exception.dart';
import '../interfaces/favorites_repository.dart';

/// Collection users/{uid}/favorites : un document par favori.
class FirestoreFavoritesRepository implements FavoritesRepository {
  final FirebaseFirestore _db;
  FirestoreFavoritesRepository({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _favorites(String uid) =>
      _db.collection('users').doc(uid).collection('favorites');

  @override
  Stream<Set<String>> watch(String uid) => _favorites(uid).snapshots().map((s) => s.docs.map((d) => d.id).toSet());

  @override
  Future<void> setFavorite(String uid, String id, bool favorite) async {
    try {
      final doc = _favorites(uid).doc(id);
      favorite ? await doc.set({'createdAt': FieldValue.serverTimestamp()}) : await doc.delete();
    } catch (e) {
      throw AppException.from(e);
    }
  }
}
