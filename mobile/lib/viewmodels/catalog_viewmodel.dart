import '../core/errors/app_exception.dart';
import '../models/catalog_item.dart';
import '../models/furniture_item.dart';
import '../models/purchase_check.dart';
import '../models/room.dart';
import '../repositories/interfaces/auth_repository.dart';
import '../repositories/interfaces/catalog_repository.dart';
import '../repositories/interfaces/item_repository.dart';
import 'base_viewmodel.dart';

/// Catalogue de meubles : liste filtrable + ajout d'un meuble dans une pièce.
class CatalogViewModel extends BaseViewModel {
  final CatalogRepository _catalog;
  final ItemRepository _items;
  final AuthRepository _auth;

  CatalogViewModel(this._catalog, this._items, this._auth);

  List<CatalogCategory> categories = [];
  List<CatalogItem> items = [];
  int? selectedCategory;
  String query = '';
  bool loaded = false;

  Future<void> load() async {
    final ok = await runBusy(() async {
      if (categories.isEmpty) categories = await _catalog.categories();
      items = await _catalog.items(categoryId: selectedCategory, query: query);
    });
    if (ok) loaded = true;
    safeNotify();
  }

  Future<void> selectCategory(int? id) {
    selectedCategory = id;
    return load();
  }

  Future<void> search(String value) {
    query = value.trim();
    return load();
  }

  /// Dit si ce meuble tient dans la pièce et dans son budget (null si les meubles de la pièce sont illisibles).
  Future<PurchaseCheck?> checkPurchase(CatalogItem item, Room room) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    try {
      final items = await _items.watchItems(uid, room.id).first;
      return PurchaseCheck.evaluate(
        room: room,
        items: items,
        price: item.price,
        widthCm: item.widthCm.toDouble(),
        depthCm: item.depthCm.toDouble(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Ajoute le meuble du catalogue à la liste « À acheter » de la pièce.
  Future<bool> addToRoom(CatalogItem item, Room room) {
    return runBusy(() async {
      final uid = _auth.currentUser?.uid;
      if (uid == null) throw const AppException('Session expirée, reconnecte-toi.');
      await _items.addItem(
        uid,
        FurnitureItem(
          id: '',
          roomId: room.id,
          name: item.name,
          category: _localCategory(item.category),
          price: item.price,
          widthCm: item.widthCm.toDouble(),
          depthCm: item.depthCm.toDouble(),
          heightCm: item.heightCm.toDouble(),
          photoUrl: item.imageUrl,
          catalogId: item.id,
          model3dUrl: item.model3dUrl,
          createdAt: DateTime.now(),
        ),
      );
    });
  }

  /// Les catégories du catalogue peuvent différer de la liste de l'application.
  static String _localCategory(String name) =>
      kFurnitureCategories.firstWhere((c) => c.toLowerCase() == name.toLowerCase(), orElse: () => 'Autre');
}
