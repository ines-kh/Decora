import '../../models/app_user.dart';
import '../../models/catalog_item.dart';

/// Données saisies par le vendeur pour créer ou modifier un meuble du catalogue.
class CatalogDraft {
  final int categoryId;
  final String name;
  final String description;
  final double price;
  final int widthCm;
  final int depthCm;
  final int heightCm;
  final String style;
  final String? imageUrl;
  final int stock;

  const CatalogDraft({
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    required this.widthCm,
    required this.depthCm,
    required this.heightCm,
    required this.style,
    this.imageUrl,
    required this.stock,
  });

  CatalogDraft withImage(String? url) => CatalogDraft(
    categoryId: categoryId,
    name: name,
    description: description,
    price: price,
    widthCm: widthCm,
    depthCm: depthCm,
    heightCm: heightCm,
    style: style,
    imageUrl: url,
    stock: stock,
  );

  factory CatalogDraft.fromItem(CatalogItem i) => CatalogDraft(
    categoryId: i.categoryId,
    name: i.name,
    description: i.description,
    price: i.price,
    widthCm: i.widthCm,
    depthCm: i.depthCm,
    heightCm: i.heightCm,
    style: i.style,
    imageUrl: i.imageUrl,
    stock: i.stock,
  );

  Map<String, dynamic> toJson() => {
    'categoryId': categoryId,
    'name': name,
    'description': description,
    'price': price,
    'widthCm': widthCm,
    'depthCm': depthCm,
    'heightCm': heightCm,
    'style': style,
    'imageUrl': imageUrl,
    'stock': stock,
  };
}

/// Gestion du catalogue des meubles à vendre (réservée au vendeur, côté serveur).
abstract class CatalogAdminRepository {
  /// Déclare au serveur le rôle du compte (le serveur ne lit pas Firestore).
  Future<void> syncRole(UserRole role);

  Future<CatalogItem> create(CatalogDraft draft);

  Future<CatalogItem> update(int id, CatalogDraft draft);

  Future<void> updateStock(int id, int stock);

  Future<void> delete(int id);
}
