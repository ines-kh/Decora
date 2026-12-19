import '../models/furniture_item.dart';
import '../models/room.dart';
import 'layout.dart';

/// Dimensions habituelles (en cm : largeur, profondeur, hauteur) quand un meuble n'en a pas.
const _defaultSizes = <String, (double, double, double)>{
  'Lit': (160, 200, 100),
  'Canapé': (200, 90, 85),
  'Chaise': (45, 45, 90),
  'Table': (120, 80, 75),
  'Bureau': (120, 60, 75),
  'Armoire': (100, 55, 200),
  'Étagère': (80, 30, 180),
  'Lampe': (35, 35, 160),
  'Tapis': (200, 140, 2),
  'Décoration': (40, 40, 60),
  'Autre': (60, 60, 60),
};

extension FurnitureToPlan on FurnitureItem {
  /// Le meuble tel que le planificateur 3D le voit.
  PlanItem toPlanItem() {
    final d = _defaultSizes[category] ?? _defaultSizes['Autre']!;
    return PlanItem(
      id: id,
      name: name,
      category: category,
      width: widthCm > 0 ? widthCm : d.$1,
      depth: depthCm > 0 ? depthCm : d.$2,
      height: heightCm > 0 ? heightCm : d.$3,
      placement: isPlaced ? Placement(posX!, posZ!, rotationDeg ?? 0) : null,
      imageUrl: photoUrl,
      modelUrl: model3dUrl,
    );
  }

  /// Recopie la place calculée par le planificateur dans le meuble.
  FurnitureItem withPlacement(Placement? p) =>
      p == null ? copyWith(clearPlacement: true) : copyWith(posX: p.x, posZ: p.z, rotationDeg: p.rotationDeg);
}

extension RoomToSpace on Room {
  RoomSpace toSpace() => RoomSpace(widthCm, lengthCm);
}

/// Émoji de chaque catégorie de meuble (plateau et pastilles du planificateur).
const categoryEmoji = <String, String>{
  'Lit': '🛏️',
  'Canapé': '🛋️',
  'Chaise': '🪑',
  'Table': '🍽️',
  'Bureau': '💻',
  'Armoire': '🚪',
  'Étagère': '📚',
  'Lampe': '💡',
  'Tapis': '🟫',
  'Décoration': '🪴',
  'Autre': '📦',
};
