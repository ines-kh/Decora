import 'dart:math' as math;
import 'dart:ui' show Color;

import 'camera.dart';
import 'layout.dart';
import 'vec3.dart';

/// Une pièce d'un meuble : un pavé défini en fractions du meuble.
/// x et z vont de -0.5 à 0.5 (largeur et profondeur), y de 0 à 1 (hauteur).
class ModelPart {
  final double x0, y0, z0, x1, y1, z1;
  final Color color;
  const ModelPart(this.x0, this.y0, this.z0, this.x1, this.y1, this.z1, this.color);
}

/// Modèles 3D simplifiés (style « low-poly ») de chaque catégorie de meuble.
class FurnitureModels {
  FurnitureModels._();

  static List<ModelPart> forCategory(String category) => switch (category) {
    'Lit' => _bed,
    'Canapé' => _sofa,
    'Chaise' => _chair,
    'Table' => _table,
    'Bureau' => _desk,
    'Armoire' => _wardrobe,
    'Étagère' => _shelf,
    'Lampe' => _lamp,
    'Tapis' => _rug,
    'Décoration' => _decor,
    _ => _box,
  };

  static const _wood = Color(0xFF8D6E63);
  static const _lightWood = Color(0xFFC9A27E);

  static const _bed = [
    ModelPart(-0.5, 0.0, -0.5, 0.5, 0.38, 0.5, _wood),
    ModelPart(-0.46, 0.38, -0.42, 0.46, 0.58, 0.5, Color(0xFFF3EEE6)),
    ModelPart(-0.5, 0.0, -0.5, 0.5, 1.0, -0.44, Color(0xFF6D4C41)),
    ModelPart(-0.4, 0.58, -0.4, -0.05, 0.72, -0.15, Color(0xFFFFFFFF)),
    ModelPart(0.05, 0.58, -0.4, 0.4, 0.72, -0.15, Color(0xFFFFFFFF)),
    ModelPart(-0.46, 0.5, 0.0, 0.46, 0.6, 0.5, Color(0xFF7986CB)),
  ];

  static const _sofa = [
    ModelPart(-0.5, 0.0, -0.5, 0.5, 0.42, 0.5, Color(0xFF3F51B5)),
    ModelPart(-0.5, 0.0, -0.5, 0.5, 1.0, -0.28, Color(0xFF3949AB)),
    ModelPart(-0.5, 0.0, -0.5, -0.38, 0.72, 0.5, Color(0xFF303F9F)),
    ModelPart(0.38, 0.0, -0.5, 0.5, 0.72, 0.5, Color(0xFF303F9F)),
    ModelPart(-0.38, 0.42, -0.28, 0.0, 0.58, 0.5, Color(0xFF7986CB)),
    ModelPart(0.0, 0.42, -0.28, 0.38, 0.58, 0.5, Color(0xFF7986CB)),
  ];

  static const _chair = [
    ModelPart(-0.5, 0.45, -0.5, 0.5, 0.55, 0.5, _lightWood),
    ModelPart(-0.5, 0.55, -0.5, 0.5, 1.0, -0.38, _wood),
    ModelPart(-0.5, 0.0, -0.5, -0.36, 0.45, -0.36, _wood),
    ModelPart(0.36, 0.0, -0.5, 0.5, 0.45, -0.36, _wood),
    ModelPart(-0.5, 0.0, 0.36, -0.36, 0.45, 0.5, _wood),
    ModelPart(0.36, 0.0, 0.36, 0.5, 0.45, 0.5, _wood),
  ];

  static const _table = [
    ModelPart(-0.5, 0.88, -0.5, 0.5, 1.0, 0.5, _lightWood),
    ModelPart(-0.45, 0.0, -0.45, -0.34, 0.88, -0.34, _wood),
    ModelPart(0.34, 0.0, -0.45, 0.45, 0.88, -0.34, _wood),
    ModelPart(-0.45, 0.0, 0.34, -0.34, 0.88, 0.45, _wood),
    ModelPart(0.34, 0.0, 0.34, 0.45, 0.88, 0.45, _wood),
  ];

  static const _desk = [
    ModelPart(-0.5, 0.9, -0.5, 0.5, 1.0, 0.5, _lightWood),
    ModelPart(-0.5, 0.0, -0.5, -0.4, 0.9, 0.5, _wood),
    ModelPart(0.4, 0.0, -0.5, 0.5, 0.9, 0.5, _wood),
    ModelPart(-0.4, 0.3, -0.5, 0.4, 0.9, -0.44, Color(0xFF6D4C41)),
    ModelPart(-0.2, 1.0, -0.15, 0.2, 1.22, -0.05, Color(0xFF37474F)),
  ];

  static const _wardrobe = [
    ModelPart(-0.5, 0.0, -0.5, 0.5, 1.0, 0.5, Color(0xFFA1887F)),
    ModelPart(-0.01, 0.04, 0.5, 0.01, 0.96, 0.505, Color(0xFF5D4037)),
    ModelPart(-0.08, 0.45, 0.5, -0.04, 0.58, 0.52, Color(0xFFFFD54F)),
    ModelPart(0.04, 0.45, 0.5, 0.08, 0.58, 0.52, Color(0xFFFFD54F)),
  ];

  static const _shelf = [
    ModelPart(-0.5, 0.0, -0.5, 0.5, 1.0, -0.42, Color(0xFFA1887F)),
    ModelPart(-0.5, 0.0, -0.5, -0.44, 1.0, 0.5, _wood),
    ModelPart(0.44, 0.0, -0.5, 0.5, 1.0, 0.5, _wood),
    ModelPart(-0.5, 0.0, -0.5, 0.5, 0.04, 0.5, _wood),
    ModelPart(-0.5, 0.32, -0.5, 0.5, 0.36, 0.5, _wood),
    ModelPart(-0.5, 0.66, -0.5, 0.5, 0.7, 0.5, _wood),
    ModelPart(-0.5, 0.96, -0.5, 0.5, 1.0, 0.5, _wood),
    ModelPart(-0.3, 0.36, -0.2, -0.1, 0.6, 0.1, Color(0xFFE57373)),
    ModelPart(0.1, 0.7, -0.2, 0.3, 0.88, 0.1, Color(0xFF4DB6AC)),
  ];

  static const _lamp = [
    ModelPart(-0.4, 0.0, -0.4, 0.4, 0.04, 0.4, Color(0xFF424242)),
    ModelPart(-0.05, 0.04, -0.05, 0.05, 0.72, 0.05, Color(0xFF616161)),
    ModelPart(-0.45, 0.72, -0.45, 0.45, 1.0, 0.45, Color(0xFFFFD54F)),
  ];

  static const _rug = [
    ModelPart(-0.5, 0.0, -0.5, 0.5, 1.0, 0.5, Color(0xFFE57373)),
    ModelPart(-0.42, 1.0, -0.42, 0.42, 1.2, 0.42, Color(0xFFFFCDD2)),
  ];

  static const _decor = [
    ModelPart(-0.35, 0.0, -0.35, 0.35, 0.4, 0.35, Color(0xFF26A69A)),
    ModelPart(-0.5, 0.4, -0.5, 0.5, 0.85, 0.5, Color(0xFF66BB6A)),
    ModelPart(-0.25, 0.85, -0.25, 0.25, 1.0, 0.25, Color(0xFF81C784)),
  ];

  static const _box = [ModelPart(-0.5, 0.0, -0.5, 0.5, 1.0, 0.5, Color(0xFF90A4AE))];
}

/// Conversion entre le repère du meuble et celui de la pièce.
class ItemTransform {
  final double cx, cz, cosT, sinT;
  ItemTransform(Placement p)
    : cx = p.x,
      cz = p.z,
      cosT = math.cos(p.rotationDeg * math.pi / 180),
      sinT = math.sin(p.rotationDeg * math.pi / 180);

  /// Point local (lx, ly, lz) -> point de la pièce.
  Vec3 toWorld(double lx, double ly, double lz) => Vec3(cx + lx * cosT + lz * sinT, ly, cz - lx * sinT + lz * cosT);

  /// Direction locale -> direction de la pièce (sans translation).
  Vec3 dirToWorld(Vec3 d) => Vec3(d.x * cosT + d.z * sinT, d.y, -d.x * sinT + d.z * cosT);

  Vec3 toLocal(Vec3 w) => Vec3((w.x - cx) * cosT - (w.z - cz) * sinT, w.y, (w.x - cx) * sinT + (w.z - cz) * cosT);
  Vec3 dirToLocal(Vec3 d) => Vec3(d.x * cosT - d.z * sinT, d.y, d.x * sinT + d.z * cosT);
}

/// Sélection d'un meuble par un rayon (appui sur l'écran).
class ItemPicker {
  ItemPicker._();

  /// Distance le long du rayon jusqu'au meuble, ou null s'il n'est pas touché.
  static double? hit(Ray ray, PlanItem item) {
    final p = item.placement;
    if (p == null) return null;
    final t = ItemTransform(p);
    final o = t.toLocal(ray.origin);
    final d = t.dirToLocal(ray.direction);
    final min = [-item.width / 2, 0.0, -item.depth / 2];
    final max = [item.width / 2, item.height, item.depth / 2];
    final origin = [o.x, o.y, o.z];
    final dir = [d.x, d.y, d.z];
    var tNear = -double.infinity, tFar = double.infinity;
    for (var i = 0; i < 3; i++) {
      if (dir[i].abs() < 1e-9) {
        if (origin[i] < min[i] || origin[i] > max[i]) return null;
      } else {
        var t1 = (min[i] - origin[i]) / dir[i], t2 = (max[i] - origin[i]) / dir[i];
        if (t1 > t2) {
          final tmp = t1;
          t1 = t2;
          t2 = tmp;
        }
        tNear = math.max(tNear, t1);
        tFar = math.min(tFar, t2);
        if (tNear > tFar) return null;
      }
    }
    return tFar < 0 ? null : (tNear < 0 ? 0 : tNear);
  }

  /// Le meuble le plus proche touché par le rayon.
  static PlanItem? pick(Ray ray, Iterable<PlanItem> items) {
    PlanItem? best;
    var bestT = double.infinity;
    for (final item in items) {
      final t = hit(ray, item);
      if (t != null && t < bestT) {
        bestT = t;
        best = item;
      }
    }
    return best;
  }
}
