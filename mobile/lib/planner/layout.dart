import 'dart:math' as math;

/// Dimensions de la pièce (en cm). Le sol va de (0, 0) à (width, length).
class RoomSpace {
  final double width;
  final double length;
  const RoomSpace(this.width, this.length);

  /// Hauteur sous plafond utilisée pour dessiner les murs.
  static const wallHeight = 250.0;
}

/// Emplacement d'un meuble : centre au sol (x, z) et rotation en degrés.
class Placement {
  final double x;
  final double z;
  final double rotationDeg;
  const Placement(this.x, this.z, [this.rotationDeg = 0]);

  Placement copyWith({double? x, double? z, double? rotationDeg}) =>
      Placement(x ?? this.x, z ?? this.z, rotationDeg ?? this.rotationDeg);

  @override
  bool operator ==(Object other) =>
      other is Placement && other.x == x && other.z == z && other.rotationDeg == rotationDeg;
  @override
  int get hashCode => Object.hash(x, z, rotationDeg);
  @override
  String toString() => 'Placement($x, $z, $rotationDeg°)';
}

/// Un meuble pour le planificateur. Orientation : le « dos » du meuble est du côté z négatif
/// avant rotation, et sa « face » regarde vers +z.
class PlanItem {
  final String id;
  final String name;
  final String category;
  final double width;
  final double depth;
  final double height;
  final Placement? placement;

  /// Photo et modèle 3D (.glb) du catalogue, quand le meuble en vient.
  final String? imageUrl;
  final String? modelUrl;

  const PlanItem({
    required this.id,
    required this.name,
    required this.category,
    required this.width,
    required this.depth,
    required this.height,
    this.placement,
    this.imageUrl,
    this.modelUrl,
  });

  bool get isPlaced => placement != null;

  PlanItem withPlacement(Placement? p) => PlanItem(
    id: id,
    name: name,
    category: category,
    width: width,
    depth: depth,
    height: height,
    placement: p,
    imageUrl: imageUrl,
    modelUrl: modelUrl,
  );

  /// Un tapis se pose au sol : on peut poser un meuble dessus.
  bool get isRug => category == 'Tapis';

  /// Demi-dimensions du rectangle occupé au sol, selon la rotation.
  ({double hx, double hz}) halfExtents([double? rotationDeg]) {
    final r = (rotationDeg ?? placement?.rotationDeg ?? 0) * math.pi / 180;
    final c = math.cos(r).abs(), s = math.sin(r).abs();
    return (hx: (width * c + depth * s) / 2, hz: (width * s + depth * c) / 2);
  }
}

class LayoutEngine {
  LayoutEngine._();

  /// Distance en dessous de laquelle un meuble « colle » au mur.
  static const snapDistance = 12.0;

  /// Garde le meuble à l'intérieur de la pièce.
  static Placement clamp(RoomSpace room, PlanItem item, Placement p) {
    final e = item.halfExtents(p.rotationDeg);
    final x = e.hx * 2 >= room.width ? room.width / 2 : p.x.clamp(e.hx, room.width - e.hx).toDouble();
    final z = e.hz * 2 >= room.length ? room.length / 2 : p.z.clamp(e.hz, room.length - e.hz).toDouble();
    return Placement(x, z, p.rotationDeg);
  }

  /// Colle le meuble au mur quand il en est très proche.
  static Placement snapToWalls(RoomSpace room, PlanItem item, Placement p) {
    final e = item.halfExtents(p.rotationDeg);
    var x = p.x, z = p.z;
    if ((x - e.hx).abs() < snapDistance) x = e.hx;
    if ((room.width - e.hx - x).abs() < snapDistance) x = room.width - e.hx;
    if ((z - e.hz).abs() < snapDistance) z = e.hz;
    if ((room.length - e.hz - z).abs() < snapDistance) z = room.length - e.hz;
    return Placement(x, z, p.rotationDeg);
  }

  /// Deux meubles se chevauchent-ils au sol ? (les tapis ne gênent personne)
  static bool overlaps(PlanItem a, Placement pa, PlanItem b) {
    final pb = b.placement;
    if (pb == null || a.isRug || b.isRug) return false;
    final ea = a.halfExtents(pa.rotationDeg), eb = b.halfExtents(pb.rotationDeg);
    return (pa.x - pb.x).abs() < ea.hx + eb.hx - 0.5 && (pa.z - pb.z).abs() < ea.hz + eb.hz - 0.5;
  }

  static bool collides(PlanItem item, Placement p, Iterable<PlanItem> others) =>
      others.any((o) => o.id != item.id && overlaps(item, p, o));

  /// Déplace un meuble vers [wanted] : reste dans la pièce, colle aux murs, et glisse le long
  /// d'un obstacle plutôt que de le traverser. Retourne la position actuelle si rien n'est possible.
  static Placement move(RoomSpace room, PlanItem item, Placement wanted, Iterable<PlanItem> others) {
    final current = item.placement ?? wanted;
    final target = snapToWalls(room, item, clamp(room, item, wanted));
    if (!collides(item, target, others)) return target;
    final slideX = Placement(target.x, current.z, target.rotationDeg);
    if (!collides(item, slideX, others)) return slideX;
    final slideZ = Placement(current.x, target.z, target.rotationDeg);
    if (!collides(item, slideZ, others)) return slideZ;
    return current;
  }

  /// Fait tourner un meuble sur place ; refuse la rotation si elle le ferait sortir ou toucher un autre meuble.
  static Placement? rotate(RoomSpace room, PlanItem item, double deltaDeg, Iterable<PlanItem> others) {
    final p = item.placement;
    if (p == null) return null;
    final turned = Placement(p.x, p.z, ((p.rotationDeg + deltaDeg) % 360 + 360) % 360);
    final fitted = clamp(room, item, turned);
    return collides(item, fitted, others) ? null : fitted;
  }

  /// Cherche une place libre en spirale autour du centre de la pièce.
  static Placement? findFreeSpot(RoomSpace room, PlanItem item, Iterable<PlanItem> others, {double step = 20}) {
    final cx = room.width / 2, cz = room.length / 2;
    final maxRing = (math.max(room.width, room.length) / step).ceil();
    for (var ring = 0; ring <= maxRing; ring++) {
      for (var i = -ring; i <= ring; i++) {
        for (var j = -ring; j <= ring; j++) {
          if (math.max(i.abs(), j.abs()) != ring) continue;
          final p = clamp(room, item, Placement(cx + i * step, cz + j * step));
          if (!collides(item, p, others)) return p;
        }
      }
    }
    return null;
  }

  /// Vérifie qu'une disposition est cohérente : tout dans la pièce, rien qui se chevauche.
  static bool isValid(RoomSpace room, Iterable<PlanItem> items) {
    final placed = items.where((i) => i.isPlaced).toList();
    for (final a in placed) {
      final e = a.halfExtents();
      final p = a.placement!;
      if (p.x - e.hx < -0.5 || p.x + e.hx > room.width + 0.5 || p.z - e.hz < -0.5 || p.z + e.hz > room.length + 0.5) {
        return false;
      }
      if (collides(a, p, placed)) return false;
    }
    return true;
  }
}
