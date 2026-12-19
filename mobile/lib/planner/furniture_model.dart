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

  /// Forme propre à certains objets (reconnus à leur nom), sinon celle de la catégorie.
  static List<ModelPart> forItem(String name, String category) {
    final n = name.toLowerCase();
    for (final (word, parts) in _named) {
      if (n.contains(word)) return parts;
    }
    return forCategory(category);
  }

  static const _named = <(String, List<ModelPart>)>[
    ('pouf', _pouf),
    ('damask', _damask),
    ('fauteuil', _armchair),
    ('velvet', _velvetSofa),
    ('cuir', _leatherSofa),
    ('tasse', _cup),
    ('voiture', _car),
    ('radio', _radio),
    ('dragon', _dragon),
    ('poisson', _fish),
    ('canard', _duck),
    ('renard', _fox),
    ('vase', _vase),
    ('photophore', _candle),
    ('lanterne', _lantern),
    ('appareil photo', _camera),
    ('panier', _basket),
    ('olives', _dish),
    ('frigérateur', _fridge),
  ];

  static const _pouf = [
    ModelPart(-0.5, 0.05, -0.3, 0.5, 0.85, 0.3, Color(0xFF8E2442)),
    ModelPart(-0.3, 0.05, -0.5, 0.3, 0.85, -0.3, Color(0xFF8E2442)),
    ModelPart(-0.3, 0.05, 0.3, 0.3, 0.85, 0.5, Color(0xFF8E2442)),
    ModelPart(-0.3, 0.85, -0.3, 0.3, 1.0, 0.3, Color(0xFFA83257)),
  ];

  static const _damask = [..._armchairFrame, ..._damaskCloth];
  static const _damaskCloth = [
    ModelPart(-0.36, 0.34, -0.3, 0.36, 0.52, 0.5, Color(0xFF7E3FA0)),
    ModelPart(-0.5, 0.34, -0.5, 0.5, 1.0, -0.3, Color(0xFF6A2C8C)),
    ModelPart(-0.5, 0.34, -0.3, -0.36, 0.68, 0.4, Color(0xFFD9B44A)),
    ModelPart(0.36, 0.34, -0.3, 0.5, 0.68, 0.4, Color(0xFFD9B44A)),
  ];

  static const _armchair = [
    ..._armchairFrame,
    ModelPart(-0.36, 0.34, -0.3, 0.36, 0.52, 0.5, Color(0xFFC96F4A)),
    ModelPart(-0.5, 0.34, -0.5, 0.5, 1.0, -0.3, Color(0xFFB35C39)),
    ModelPart(-0.5, 0.34, -0.3, -0.36, 0.68, 0.4, Color(0xFFB35C39)),
    ModelPart(0.36, 0.34, -0.3, 0.5, 0.68, 0.4, Color(0xFFB35C39)),
  ];

  static const _armchairFrame = [
    ModelPart(-0.46, 0.0, -0.46, -0.36, 0.34, -0.36, _wood),
    ModelPart(0.36, 0.0, -0.46, 0.46, 0.34, -0.36, _wood),
    ModelPart(-0.46, 0.0, 0.36, -0.36, 0.34, 0.46, _wood),
    ModelPart(0.36, 0.0, 0.36, 0.46, 0.34, 0.46, _wood),
  ];

  static const _velvetSofa = [
    ModelPart(-0.45, 0.0, -0.4, -0.4, 0.22, -0.34, Color(0xFF212121)),
    ModelPart(0.4, 0.0, -0.4, 0.45, 0.22, -0.34, Color(0xFF212121)),
    ModelPart(-0.45, 0.0, 0.34, -0.4, 0.22, 0.4, Color(0xFF212121)),
    ModelPart(0.4, 0.0, 0.34, 0.45, 0.22, 0.4, Color(0xFF212121)),
    ModelPart(-0.5, 0.22, -0.5, 0.5, 0.55, 0.5, Color(0xFF1E3A6E)),
    ModelPart(-0.5, 0.55, -0.5, 0.5, 1.0, -0.26, Color(0xFF24457F)),
  ];

  static const _leatherSofa = [
    ModelPart(-0.5, 0.0, -0.5, 0.5, 0.3, 0.5, Color(0xFF5D3A24)),
    ModelPart(-0.5, 0.3, -0.5, 0.5, 1.0, -0.28, Color(0xFF6D4428)),
    ModelPart(-0.5, 0.3, -0.28, -0.38, 0.66, 0.5, Color(0xFF5D3A24)),
    ModelPart(0.38, 0.3, -0.28, 0.5, 0.66, 0.5, Color(0xFF5D3A24)),
    ModelPart(-0.38, 0.3, -0.28, 0.0, 0.54, 0.5, Color(0xFFA8713F)),
    ModelPart(0.0, 0.3, -0.28, 0.38, 0.54, 0.5, Color(0xFFA8713F)),
  ];

  static const _cup = [
    ModelPart(-0.5, 0.0, -0.5, 0.5, 0.1, 0.5, Color(0xFFD8CFC0)),
    ModelPart(-0.28, 0.1, -0.28, 0.28, 1.0, 0.28, Color(0xFFF7F3EA)),
    ModelPart(0.28, 0.35, -0.08, 0.46, 0.75, 0.08, Color(0xFFF7F3EA)),
  ];

  static const _car = [
    ModelPart(-0.5, 0.2, -0.4, 0.5, 0.6, 0.4, Color(0xFFC62828)),
    ModelPart(-0.2, 0.6, -0.34, 0.25, 1.0, 0.34, Color(0xFFB3E5FC)),
    ModelPart(-0.4, 0.0, -0.5, -0.2, 0.35, -0.4, Color(0xFF212121)),
    ModelPart(0.2, 0.0, -0.5, 0.4, 0.35, -0.4, Color(0xFF212121)),
    ModelPart(-0.4, 0.0, 0.4, -0.2, 0.35, 0.5, Color(0xFF212121)),
    ModelPart(0.2, 0.0, 0.4, 0.4, 0.35, 0.5, Color(0xFF212121)),
  ];

  static const _radio = [
    ModelPart(-0.5, 0.0, -0.4, 0.5, 0.75, 0.4, Color(0xFF455A64)),
    ModelPart(-0.42, 0.12, 0.4, -0.14, 0.6, 0.48, Color(0xFF212121)),
    ModelPart(0.14, 0.12, 0.4, 0.42, 0.6, 0.48, Color(0xFF212121)),
    ModelPart(-0.3, 0.75, -0.08, 0.3, 1.0, 0.08, Color(0xFFB0BEC5)),
  ];

  static const _dragon = [
    ModelPart(-0.3, 0.0, -0.4, 0.3, 0.12, 0.4, Color(0xFF5D4037)),
    ModelPart(-0.35, 0.12, -0.25, 0.25, 0.55, 0.25, Color(0xFFFFA000)),
    ModelPart(0.15, 0.5, -0.15, 0.4, 1.0, 0.15, Color(0xFFFFB300)),
    ModelPart(-0.5, 0.2, -0.08, -0.35, 0.4, 0.08, Color(0xFFFF8F00)),
  ];

  static const _fish = [
    ModelPart(-0.2, 0.0, -0.3, 0.2, 0.2, 0.3, Color(0xFF5D4037)),
    ModelPart(-0.3, 0.3, -0.35, 0.5, 0.9, 0.35, Color(0xFF90A4AE)),
    ModelPart(-0.5, 0.2, -0.15, -0.3, 1.0, 0.15, Color(0xFF607D8B)),
  ];

  static const _duck = [
    ModelPart(-0.45, 0.0, -0.4, 0.3, 0.55, 0.4, Color(0xFFFFD600)),
    ModelPart(0.05, 0.55, -0.28, 0.4, 1.0, 0.28, Color(0xFFFFEA00)),
    ModelPart(0.4, 0.65, -0.14, 0.5, 0.78, 0.14, Color(0xFFFF6D00)),
  ];

  static const _fox = [
    ModelPart(-0.3, 0.0, -0.45, 0.3, 0.55, 0.2, Color(0xFFE65100)),
    ModelPart(-0.35, 0.45, 0.15, 0.35, 0.85, 0.45, Color(0xFFEF6C00)),
    ModelPart(-0.3, 0.85, 0.2, -0.12, 1.0, 0.3, Color(0xFF4E342E)),
    ModelPart(0.12, 0.85, 0.2, 0.3, 1.0, 0.3, Color(0xFF4E342E)),
    ModelPart(-0.15, 0.2, -0.5, 0.15, 0.4, -0.45, Color(0xFFFFF3E0)),
  ];

  static const _vase = [
    ModelPart(-0.3, 0.0, -0.3, 0.3, 0.5, 0.3, Color(0xFF81D4FA)),
    ModelPart(-0.04, 0.5, -0.04, 0.04, 0.8, 0.04, Color(0xFF43A047)),
    ModelPart(-0.45, 0.72, -0.2, -0.05, 0.92, 0.2, Color(0xFFEC407A)),
    ModelPart(0.05, 0.78, -0.3, 0.45, 1.0, 0.1, Color(0xFFFFCA28)),
  ];

  static const _candle = [
    ModelPart(-0.5, 0.0, -0.5, 0.5, 0.1, 0.5, Color(0xFF8D6E63)),
    ModelPart(-0.4, 0.1, -0.4, 0.4, 1.0, 0.4, Color(0x99B3E5FC)),
    ModelPart(-0.15, 0.1, 0.4, 0.15, 0.55, 0.45, Color(0xFFFFB300)),
  ];

  static const _lantern = [
    ModelPart(-0.45, 0.0, -0.45, 0.45, 0.1, 0.45, Color(0xFF37474F)),
    ModelPart(-0.34, 0.1, -0.34, 0.34, 0.75, 0.34, Color(0xFFFFCC80)),
    ModelPart(-0.45, 0.75, -0.45, 0.45, 0.86, 0.45, Color(0xFF37474F)),
    ModelPart(-0.1, 0.86, -0.1, 0.1, 1.0, 0.1, Color(0xFF546E7A)),
  ];

  static const _camera = [
    ModelPart(-0.06, 0.0, -0.06, 0.06, 0.5, 0.06, _wood),
    ModelPart(-0.45, 0.5, -0.3, 0.45, 0.95, 0.3, Color(0xFF4E342E)),
    ModelPart(-0.18, 0.58, 0.3, 0.18, 0.85, 0.5, Color(0xFF212121)),
    ModelPart(-0.3, 0.95, -0.1, -0.1, 1.0, 0.1, Color(0xFFD9B44A)),
  ];

  static const _basket = [
    ModelPart(-0.45, 0.0, -0.45, 0.45, 0.75, 0.45, Color(0xFFC19A6B)),
    ModelPart(-0.5, 0.75, -0.5, 0.5, 0.9, 0.5, Color(0xFFA47B4F)),
    ModelPart(-0.3, 0.9, -0.3, 0.3, 1.0, 0.3, Color(0xFF80CBC4)),
  ];

  static const _dish = [
    ModelPart(-0.5, 0.0, -0.5, 0.5, 0.4, 0.5, Color(0xFF9FA8DA)),
    ModelPart(-0.3, 0.4, -0.2, -0.05, 1.0, 0.05, Color(0xFF827717)),
    ModelPart(0.08, 0.4, 0.0, 0.32, 1.0, 0.25, Color(0xFF558B2F)),
  ];

  static const _fridge = [
    ModelPart(-0.5, 0.0, -0.5, 0.5, 1.0, 0.45, Color(0xFFCFD8DC)),
    ModelPart(-0.42, 0.08, 0.45, 0.42, 0.9, 0.47, Color(0xFF81D4FA)),
    ModelPart(0.3, 0.4, 0.47, 0.36, 0.65, 0.5, Color(0xFF455A64)),
  ];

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
