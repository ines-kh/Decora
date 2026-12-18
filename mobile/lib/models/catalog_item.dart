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
  });

  String get dimensionsLabel => '$widthCm × $depthCm × $heightCm cm';

  factory CatalogItem.fromJson(Map<String, dynamic> j) => CatalogItem(
        id: (j['id'] as num).toInt(),
        name: j['name'] as String? ?? '',
        description: j['description'] as String? ?? '',
        price: (j['price'] as num?)?.toDouble() ?? 0,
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
      );
}
