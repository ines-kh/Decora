/// Meuble du catalogue (base MySQL, servi par le backend).
class CatalogItem {
  final int id;
  final String name;
  final String description;
  final double price;
  final int widthCm;
  final int depthCm;
  final int heightCm;
  final String style;
  final String? imageUrl;
  final String? model3dUrl;
  final int categoryId;
  final String category;
  final String? categoryIcon;
  final String? reason; // explication de l'assistant quand il suggère ce meuble

  /// Exemplaires en stock chez le vendeur (0 = épuisé).
  final int stock;

  const CatalogItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.widthCm,
    required this.depthCm,
    required this.heightCm,
    required this.style,
    this.imageUrl,
    this.model3dUrl,
    required this.categoryId,
    required this.category,
    this.categoryIcon,
    this.reason,
    this.stock = 10,
  });

  bool get inStock => stock > 0;

  String get dimensionsLabel => '$widthCm × $depthCm × $heightCm cm';

  /// MySQL renvoie les DECIMAL sous forme de texte ("899.00") : on accepte les deux.
  static double _toDouble(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;

  factory CatalogItem.fromJson(Map<String, dynamic> j) => CatalogItem(
    id: (j['id'] as num).toInt(),
    name: j['name'] as String? ?? '',
    description: j['description'] as String? ?? '',
    price: _toDouble(j['price']),
    widthCm: (j['width_cm'] as num?)?.toInt() ?? 0,
    depthCm: (j['depth_cm'] as num?)?.toInt() ?? 0,
    heightCm: (j['height_cm'] as num?)?.toInt() ?? 0,
    style: j['style'] as String? ?? '',
    imageUrl: j['image_url'] as String?,
    model3dUrl: j['model_3d_url'] as String?,
    categoryId: (j['category_id'] as num?)?.toInt() ?? 0,
    category: j['category'] as String? ?? '',
    categoryIcon: j['category_icon'] as String?,
    reason: j['reason'] as String?,
    stock: (j['stock'] as num?)?.toInt() ?? 10,
  );
}

/// Catégorie du catalogue (Lit, Canapé, Lampe…).
class CatalogCategory {
  final int id;
  final String name;
  final String? icon;

  const CatalogCategory({required this.id, required this.name, this.icon});

  factory CatalogCategory.fromJson(Map<String, dynamic> j) =>
      CatalogCategory(id: (j['id'] as num).toInt(), name: j['name'] as String? ?? '', icon: j['icon'] as String?);
}
