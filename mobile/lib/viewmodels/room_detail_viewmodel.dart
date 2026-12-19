import 'dart:async';

import 'package:cross_file/cross_file.dart';

import '../core/errors/app_exception.dart';
import '../models/furniture_item.dart';
import '../models/room.dart';
import '../repositories/interfaces/auth_repository.dart';
import '../repositories/interfaces/item_repository.dart';
import '../repositories/interfaces/room_repository.dart';
import '../services/cloudinary_service.dart';
import 'base_viewmodel.dart';

/// Détail d'une pièce : la pièce et ses meubles en temps réel.
class RoomDetailViewModel extends BaseViewModel {
  final String roomId;
  final RoomRepository _rooms;
  final ItemRepository _itemsRepo;
  final AuthRepository _auth;
  final CloudinaryService _cloudinary;

  StreamSubscription<Room?>? _roomSub;
  StreamSubscription<List<FurnitureItem>>? _itemsSub;

  Room? room;
  List<FurnitureItem> items = [];
  bool loadingItems = true;
  bool roomDeleted = false;
  ItemStatus? filter;

  RoomDetailViewModel({
    required this.roomId,
    required RoomRepository rooms,
    required ItemRepository items,
    required AuthRepository auth,
    required CloudinaryService cloudinary,
    Room? initialRoom,
  }) : _rooms = rooms,
       _itemsRepo = items,
       _auth = auth,
       _cloudinary = cloudinary,
       room = initialRoom {
    _listen();
  }

  String get _uid => _auth.currentUser!.uid;

  List<FurnitureItem> get visibleItems => filter == null ? items : items.where((i) => i.status == filter).toList();

  /// Total de ce qui est acheté ou à acheter (le déjà possédé ne coûte rien).
  double get plannedSpend => items.where((i) => i.status != ItemStatus.owned).fold(0, (sum, i) => sum + i.price);

  /// Montant des meubles déjà achetés.
  double get boughtSpend => items.where((i) => i.status == ItemStatus.bought).fold(0, (sum, i) => sum + i.price);

  /// Montant des meubles qu'il reste à acheter.
  double get wishlistSpend => items.where((i) => i.status == ItemStatus.wishlist).fold(0, (sum, i) => sum + i.price);

  int get ownedCount => items.where((i) => i.status == ItemStatus.owned).length;

  /// Ce qu'il reste du budget (négatif en cas de dépassement).
  double get remaining => (room?.budget ?? 0) - plannedSpend;

  double get budgetUsage => (room == null || room!.budget <= 0) ? 0 : plannedSpend / room!.budget;

  bool get overBudget => budgetUsage > 1;

  void setFilter(ItemStatus? value) {
    filter = value;
    safeNotify();
  }

  void _listen() {
    _roomSub = _rooms.watchRoom(_uid, roomId).listen((r) {
      if (r == null) {
        roomDeleted = true;
      } else {
        room = r;
      }
      safeNotify();
    });
    _itemsSub = _itemsRepo
        .watchItems(_uid, roomId)
        .listen(
          (data) {
            items = data;
            loadingItems = false;
            safeNotify();
          },
          onError: (Object _) {
            loadingItems = false;
            setError('Impossible de charger les meubles.');
          },
        );
  }

  Future<bool> saveItem({FurnitureItem? existing, required FurnitureItem draft, XFile? photo}) {
    return runBusy(() async {
      String? photoUrl = draft.photoUrl;
      if (photo != null) photoUrl = await _cloudinary.uploadImage(photo, folder: 'decora/items');
      final item = draft.copyWith(photoUrl: photoUrl);
      if (existing == null) {
        await _itemsRepo.addItem(_uid, item);
      } else {
        await _itemsRepo.updateItem(_uid, item);
      }
    });
  }

  Future<bool> toggleBought(FurnitureItem item) {
    final next = item.status == ItemStatus.bought ? ItemStatus.wishlist : ItemStatus.bought;
    return runBusy(() => _itemsRepo.updateItem(_uid, item.copyWith(status: next)));
  }

  /// Enregistre la place des meubles dans le plan 3D (sans afficher d'indicateur de chargement).
  /// Enregistre les couleurs choisies pour la vue 3D.
  Future<bool> saveColors(Room base, {int? wall, int? floor}) async {
    try {
      final updated = base.copyWith(wallColor: wall, floorColor: floor);
      await _rooms.updateRoom(_uid, updated);
      room = updated;
      safeNotify();
      return true;
    } catch (e) {
      setError(AppException.from(e).message);
      return false;
    }
  }

  Future<bool> savePlacements(Iterable<FurnitureItem> changed) async {
    try {
      for (final item in changed) {
        await _itemsRepo.updateItem(_uid, item);
      }
      return true;
    } catch (e) {
      setError(AppException.from(e).message);
      return false;
    }
  }

  Future<bool> deleteItem(String itemId) => runBusy(() => _itemsRepo.deleteItem(_uid, roomId, itemId));

  @override
  void dispose() {
    _roomSub?.cancel();
    _itemsSub?.cancel();
    super.dispose();
  }
}
