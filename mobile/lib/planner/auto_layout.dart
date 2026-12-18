import 'dart:math' as math;

import 'layout.dart';
import 'openings.dart';

/// Agencement automatique : place les meubles comme le ferait un décorateur
/// (lit et armoire contre un mur, chaises face à la table, lampes dans les coins…).
/// Résultat toujours valide : aucun meuble ne sort de la pièce ni n'en chevauche un autre.
class AutoLayout {
  AutoLayout._();

  /// Ordre de placement : les gros meubles d'abord, puis ceux qui dépendent d'eux.
  static const _order = [
    'Lit',
    'Armoire',
    'Canapé',
    'Bureau',
    'Table',
    'Étagère',
    'Tapis',
    'Chaise',
    'Lampe',
    'Décoration',
    'Autre',
  ];

  static const _againstWall = {'Lit', 'Armoire', 'Canapé', 'Bureau', 'Étagère'};

  /// Calcule une disposition pour [items] (en gardant ceux déjà placés si [keepPlaced]).
  static Map<String, Placement> arrange(
    RoomSpace room,
    List<PlanItem> items, {
    List<RoomOpening> openings = const [],
    bool keepPlaced = false,
  }) {
    final placed = <PlanItem>[if (keepPlaced) ...items.where((i) => i.isPlaced)];
    final todo = items.where((i) => !keepPlaced || !i.isPlaced).toList()
      ..sort((a, b) => _rank(a.category).compareTo(_rank(b.category)));
    final zones = [for (final o in openings.where((o) => o.isDoor)) o.clearance(room)];
    final result = <String, Placement>{};

    for (final item in todo) {
      final best = _best(room, item, placed, openings, zones);
      if (best == null) continue;
      final done = item.withPlacement(best);
      placed.add(done);
      result[item.id] = best;
    }
    return result;
  }

  static int _rank(String c) {
    final i = _order.indexOf(c);
    return i < 0 ? _order.length : i;
  }

  static Placement? _best(
    RoomSpace room,
    PlanItem item,
    List<PlanItem> placed,
    List<RoomOpening> openings,
    List<({double x0, double z0, double x1, double z1})> zones,
  ) {
    Placement? best;
    var bestScore = double.infinity;
    for (final rot in const [0.0, 90.0, 180.0, 270.0]) {
      final e = item.halfExtents(rot);
      if (e.hx * 2 > room.width || e.hz * 2 > room.length) continue;
      for (var x = e.hx; x <= room.width - e.hx + 0.01; x += 10) {
        for (var z = e.hz; z <= room.length - e.hz + 0.01; z += 10) {
          final p = Placement(x, z, rot);
          if (LayoutEngine.collides(item, p, placed)) continue;
          if (!item.isRug && zones.any((r) => _hits(item, p, r))) continue;
          final s = _score(room, item, p, placed, openings);
          if (s < bestScore) {
            bestScore = s;
            best = p;
          }
        }
      }
    }
    return best;
  }

  static bool _hits(PlanItem item, Placement p, ({double x0, double z0, double x1, double z1}) r) {
    final e = item.halfExtents(p.rotationDeg);
    return p.x + e.hx > r.x0 && p.x - e.hx < r.x1 && p.z + e.hz > r.z0 && p.z - e.hz < r.z1;
  }

  /// Plus le score est petit, meilleure est la position.
  static double _score(RoomSpace room, PlanItem item, Placement p, List<PlanItem> placed, List<RoomOpening> openings) {
    final e = item.halfExtents(p.rotationDeg);
    final cx = room.width / 2, cz = room.length / 2;
    final wallGap = [p.x - e.hx, room.width - p.x - e.hx, p.z - e.hz, room.length - p.z - e.hz].reduce(math.min);
    var s = 0.0;

    if (_againstWall.contains(item.category)) {
      s += wallGap * 4 + backGap(room, item, p) * 6; // dos au mur
      s += _windowPenalty(room, item, p, openings);
      if (item.category == 'Lit') s += _distance(p.x, p.z, cx, cz) * 0.15; // plutôt vers le milieu du mur
    } else if (item.category == 'Table') {
      s += _distance(p.x, p.z, cx, cz) * 1.5 + p.rotationDeg.abs() * 0.01;
    } else if (item.category == 'Chaise') {
      final t = placed.where((o) => o.category == 'Table' || o.category == 'Bureau');
      if (t.isEmpty) {
        s += wallGap * 2;
      } else {
        final target = t.reduce(
          (a, b) =>
              _distance(p.x, p.z, a.placement!.x, a.placement!.z) < _distance(p.x, p.z, b.placement!.x, b.placement!.z)
              ? a
              : b,
        );
        s +=
            _distance(p.x, p.z, target.placement!.x, target.placement!.z) * 2 +
            facingError(p, target.placement!.x, target.placement!.z) * 1.5;
      }
    } else if (item.isRug) {
      final bed = placed.where((o) => o.category == 'Lit');
      final sofa = placed.where((o) => o.category == 'Canapé');
      final anchor = bed.isNotEmpty ? bed.first : (sofa.isNotEmpty ? sofa.first : null);
      s += anchor != null
          ? _distance(p.x, p.z, anchor.placement!.x, anchor.placement!.z) * 1.2
          : _distance(p.x, p.z, cx, cz) * 2;
    } else if (item.category == 'Lampe' || item.category == 'Décoration') {
      final corner = [
        _distance(p.x, p.z, 0, 0),
        _distance(p.x, p.z, room.width, 0),
        _distance(p.x, p.z, 0, room.length),
        _distance(p.x, p.z, room.width, room.length),
      ].reduce(math.min);
      s += corner * 2 + p.rotationDeg.abs() * 0.01;
    } else {
      s += wallGap * 3;
    }
    return s;
  }

  /// Distance entre le dos du meuble et le mur vers lequel il est tourné (0 = collé).
  static double backGap(RoomSpace room, PlanItem item, Placement p) {
    final e = item.halfExtents(p.rotationDeg);
    switch (((p.rotationDeg % 360) + 360) % 360 ~/ 90) {
      case 0:
        return p.z - e.hz; // dos au mur nord
      case 1:
        return p.x - e.hx; // dos au mur ouest
      case 2:
        return room.length - p.z - e.hz; // dos au mur sud
      default:
        return room.width - p.x - e.hx; // dos au mur est
    }
  }

  /// Écart (en degrés) entre là où regarde le meuble et le point (tx, tz).
  static double facingError(Placement p, double tx, double tz) {
    final want = math.atan2(tx - p.x, tz - p.z) * 180 / math.pi;
    var diff = (want - p.rotationDeg) % 360;
    if (diff > 180) diff -= 360;
    if (diff < -180) diff += 360;
    return diff.abs();
  }

  /// Vrai si un meuble haut cache une fenêtre (ou presque) à cette position.
  static bool blocksWindow(RoomSpace room, PlanItem item, Placement p, List<RoomOpening> openings) =>
      _blockedWindows(room, item, p, openings) > 0;

  static int _blockedWindows(RoomSpace room, PlanItem item, Placement p, List<RoomOpening> openings) {
    if (item.height < 120) return 0;
    final e = item.halfExtents(p.rotationDeg);
    var count = 0;
    for (final o in openings.where((o) => !o.isDoor)) {
      final a = o.pointOnWall(room, o.center - o.width / 2, 0), b = o.pointOnWall(room, o.center + o.width / 2, 0);
      final x0 = math.min(a.x, b.x), x1 = math.max(a.x, b.x), z0 = math.min(a.z, b.z), z1 = math.max(a.z, b.z);
      final near = p.x + e.hx > x0 - 20 && p.x - e.hx < x1 + 20 && p.z + e.hz > z0 - 20 && p.z - e.hz < z1 + 20;
      if (near) count++;
    }
    return count;
  }

  /// Évite de cacher une fenêtre derrière un meuble haut.
  static double _windowPenalty(RoomSpace room, PlanItem item, Placement p, List<RoomOpening> openings) =>
      _blockedWindows(room, item, p, openings) * 400.0;

  static double _distance(double ax, double az, double bx, double bz) =>
      math.sqrt((ax - bx) * (ax - bx) + (az - bz) * (az - bz));
}
