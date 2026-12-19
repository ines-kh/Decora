import 'dart:async';

import 'package:cross_file/cross_file.dart';

import '../models/room.dart';
import '../repositories/interfaces/auth_repository.dart';
import '../repositories/interfaces/room_repository.dart';
import '../services/cloudinary_service.dart';
import 'base_viewmodel.dart';

/// Liste des pièces (temps réel) + création / modification / suppression.
class RoomsViewModel extends BaseViewModel {
  final RoomRepository _rooms;
  final AuthRepository _auth;
  final CloudinaryService _cloudinary;
  StreamSubscription<List<Room>>? _sub;

  List<Room> _items = [];
  bool _firstLoad = true;
  String _query = '';

  RoomsViewModel(this._rooms, this._auth, this._cloudinary) {
    _listen();
  }

  String get _uid => _auth.currentUser!.uid;

  bool get isFirstLoad => _firstLoad;

  List<Room> get rooms {
    if (_query.isEmpty) return _items;
    final q = _query.toLowerCase();
    return _items.where((r) => r.name.toLowerCase().contains(q) || r.type.label.toLowerCase().contains(q)).toList();
  }

  double get totalBudget => _items.fold(0, (sum, r) => sum + r.budget);

  void search(String value) {
    _query = value.trim();
    safeNotify();
  }

  void _listen() {
    _sub = _rooms
        .watchRooms(_uid)
        .listen(
          (data) {
            _items = data;
            _firstLoad = false;
            safeNotify();
          },
          onError: (Object e) {
            _firstLoad = false;
            setError('Impossible de charger tes pièces.');
          },
        );
  }

  Future<bool> saveRoom({Room? existing, required Room draft, XFile? photo}) {
    return runBusy(() async {
      String? photoUrl = draft.photoUrl;
      if (photo != null) photoUrl = await _cloudinary.uploadImage(photo, folder: 'decora/rooms');
      final room = draft.copyWith(photoUrl: photoUrl);
      if (existing == null) {
        await _rooms.addRoom(_uid, room);
      } else {
        await _rooms.updateRoom(_uid, room);
      }
    });
  }

  Future<bool> deleteRoom(String roomId) => runBusy(() => _rooms.deleteRoom(_uid, roomId));

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
