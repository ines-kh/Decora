import 'package:cloud_firestore/cloud_firestore.dart';

enum ItemStatus {
  owned('Déjà possédé'),
  wishlist('À acheter'),
  bought('Acheté');

  final String label;
  const ItemStatus(this.label);

  static ItemStatus fromName(String? name) =>
      ItemStatus.values.firstWhere((s) => s.name == name, orElse: () => ItemStatus.wishlist);
}

const List<String> kFurnitureCategories = [
  'Lit',
  'Canapé',
  'Bureau',
  'Chaise',
  'Table',
  'Armoire',
  'Étagère',
  'Lampe',
  'Tapis',
  'Décoration',
  'Autre',
];

/// Un meuble rattaché à une pièce (users/{uid}/rooms/{roomId}/items).
class FurnitureItem {
  final String id;
  final String roomId;
  final String name;
  final String category;
  final double price;
  final double widthCm;
  final double depthCm;
  final double heightCm;
  final String color;
  final ItemStatus status;
  final String? photoUrl;
  final int? catalogId; // lien optionnel vers le catalogue MySQL
  final String? model3dUrl;

  /// Place dans le plan 3D de la pièce (centre au sol en cm et rotation en degrés), null si pas encore posé.
  final double? posX;
  final double? posZ;
  final double? rotationDeg;
  final DateTime createdAt;

  const FurnitureItem({
    required this.id,
    required this.roomId,
    required this.name,
    required this.category,
    required this.price,
    this.widthCm = 0,
    this.depthCm = 0,
    this.heightCm = 0,
    this.color = '',
    this.status = ItemStatus.wishlist,
    this.photoUrl,
    this.catalogId,
    this.model3dUrl,
    this.posX,
    this.posZ,
    this.rotationDeg,
    required this.createdAt,
  });

  bool get isPlaced => posX != null && posZ != null;

  String get dimensionsLabel =>
      '${widthCm.toStringAsFixed(0)} × ${depthCm.toStringAsFixed(0)} × ${heightCm.toStringAsFixed(0)} cm';

  Map<String, dynamic> toMap() => {
    'name': name,
    'category': category,
    'price': price,
    'widthCm': widthCm,
    'depthCm': depthCm,
    'heightCm': heightCm,
    'color': color,
    'status': status.name,
    'photoUrl': photoUrl,
    'catalogId': catalogId,
    'model3dUrl': model3dUrl,
    'posX': posX,
    'posZ': posZ,
    'rotationDeg': rotationDeg,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  factory FurnitureItem.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc, String roomId) {
    final d = doc.data() ?? {};
    return FurnitureItem(
      id: doc.id,
      roomId: roomId,
      name: d['name'] as String? ?? '',
      category: d['category'] as String? ?? 'Autre',
      price: (d['price'] as num?)?.toDouble() ?? 0,
      widthCm: (d['widthCm'] as num?)?.toDouble() ?? 0,
      depthCm: (d['depthCm'] as num?)?.toDouble() ?? 0,
      heightCm: (d['heightCm'] as num?)?.toDouble() ?? 0,
      color: d['color'] as String? ?? '',
      status: ItemStatus.fromName(d['status'] as String?),
      photoUrl: d['photoUrl'] as String?,
      catalogId: (d['catalogId'] as num?)?.toInt(),
      model3dUrl: d['model3dUrl'] as String?,
      posX: (d['posX'] as num?)?.toDouble(),
      posZ: (d['posZ'] as num?)?.toDouble(),
      rotationDeg: (d['rotationDeg'] as num?)?.toDouble(),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  FurnitureItem copyWith({
    String? name,
    String? category,
    double? price,
    double? widthCm,
    double? depthCm,
    double? heightCm,
    String? color,
    ItemStatus? status,
    String? photoUrl,
    double? posX,
    double? posZ,
    double? rotationDeg,
    bool clearPlacement = false,
  }) {
    return FurnitureItem(
      id: id,
      roomId: roomId,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      widthCm: widthCm ?? this.widthCm,
      depthCm: depthCm ?? this.depthCm,
      heightCm: heightCm ?? this.heightCm,
      color: color ?? this.color,
      status: status ?? this.status,
      photoUrl: photoUrl ?? this.photoUrl,
      catalogId: catalogId,
      model3dUrl: model3dUrl,
      posX: clearPlacement ? null : (posX ?? this.posX),
      posZ: clearPlacement ? null : (posZ ?? this.posZ),
      rotationDeg: clearPlacement ? null : (rotationDeg ?? this.rotationDeg),
      createdAt: createdAt,
    );
  }
}
