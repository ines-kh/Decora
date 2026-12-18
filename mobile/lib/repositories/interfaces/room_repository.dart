import '../../models/room.dart';

abstract class RoomRepository {
  /// Liste des pièces mise à jour en temps réel.
  Stream<List<Room>> watchRooms(String uid);

  Stream<Room?> watchRoom(String uid, String roomId);

  Future<String> addRoom(String uid, Room room);

  Future<void> updateRoom(String uid, Room room);

  /// Supprime la pièce et tous ses meubles.
  Future<void> deleteRoom(String uid, String roomId);
}
