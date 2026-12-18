import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/errors/app_exception.dart';
import '../../models/furniture_item.dart';
import '../interfaces/item_repository.dart';

class FirestoreItemRepository implements ItemRepository {
  final FirebaseFirestore _db;

  FirestoreItemRepository({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _items(String uid, String roomId) =>
      _db.collection('users').doc(uid).collection('rooms').doc(roomId).collection('items');

  @override
  Stream<List<FurnitureItem>> watchItems(String uid, String roomId) {
    return _items(uid, roomId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => FurnitureItem.fromFirestore(d, roomId)).toList());
  }

  @override
  Future<void> addItem(String uid, FurnitureItem item) async {
    try {
      await _items(uid, item.roomId).add(item.toMap());
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> updateItem(String uid, FurnitureItem item) async {
    try {
      await _items(uid, item.roomId).doc(item.id).update(item.toMap());
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> deleteItem(String uid, String roomId, String itemId) async {
    try {
      await _items(uid, roomId).doc(itemId).delete();
    } catch (e) {
      throw AppException.from(e);
    }
  }
}
