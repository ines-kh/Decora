import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/errors/app_exception.dart';
import '../../models/room.dart';
import '../interfaces/room_repository.dart';

class FirestoreRoomRepository implements RoomRepository {
  final FirebaseFirestore _db;

  FirestoreRoomRepository({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _rooms(String uid) =>
      _db.collection('users').doc(uid).collection('rooms');

  @override
  Stream<List<Room>> watchRooms(String uid) {
    return _rooms(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Room.fromFirestore).toList());
  }

  @override
  Stream<Room?> watchRoom(String uid, String roomId) {
    return _rooms(uid).doc(roomId).snapshots().map((doc) => doc.exists ? Room.fromFirestore(doc) : null);
  }

  @override
  Future<String> addRoom(String uid, Room room) async {
    try {
      final ref = await _rooms(uid).add(room.toMap());
      return ref.id;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> updateRoom(String uid, Room room) async {
    try {
      await _rooms(uid).doc(room.id).update(room.toMap());
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> deleteRoom(String uid, String roomId) async {
    try {
      final roomRef = _rooms(uid).doc(roomId);
      final items = await roomRef.collection('items').get();
      final batch = _db.batch();
      for (final doc in items.docs) {
        batch.delete(doc.reference);
      }
      batch.delete(roomRef);
      await batch.commit();
    } catch (e) {
      throw AppException.from(e);
    }
  }
}
