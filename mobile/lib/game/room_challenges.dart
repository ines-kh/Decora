import '../planner/auto_layout.dart';
import '../planner/layout.dart';
import '../planner/openings.dart';

/// Ce que les règles de décoration regardent : la pièce et les meubles tels que le joueur les a posés.
class HarmonyContext {
  final RoomSpace room;
  final List<PlanItem> items;
  final List<RoomOpening> openings;

  HarmonyContext(this.room, this.items, this.openings);

  PlanItem? byId(String id) {
    for (final i in items) {
      if (i.id == id && i.isPlaced) return i;
    }
    return null;
  }
}

/// Une règle d'aménagement, vérifiée en direct pendant la partie.
class HarmonyRule {
  final String label;
  final bool Function(HarmonyContext) check;
  const HarmonyRule(this.label, this.check);

  /// Dos d'un meuble collé contre un mur.
  factory HarmonyRule.backToWall(String id, String label) => HarmonyRule(label, (c) {
    final i = c.byId(id);
    return i != null && AutoLayout.backGap(c.room, i, i.placement!) <= 8;
  });

  /// Rien devant la porte (les tapis sont tolérés).
  factory HarmonyRule.doorClear() => HarmonyRule('Porte dégagée', (c) {
    for (final d in c.openings.where((o) => o.isDoor)) {
      final z = d.clearance(c.room);
      for (final i in c.items.where((i) => i.isPlaced && !i.isRug)) {
        final e = i.halfExtents(), p = i.placement!;
        if (p.x + e.hx > z.x0 && p.x - e.hx < z.x1 && p.z + e.hz > z.z0 && p.z - e.hz < z.z1) return false;
      }
    }
    return true;
  });

  /// Aucun meuble haut devant une fenêtre.
  factory HarmonyRule.windowClear() => HarmonyRule('Fenêtre dégagée', (c) {
    for (final i in c.items.where((i) => i.isPlaced)) {
      if (AutoLayout.blocksWindow(c.room, i, i.placement!, c.openings)) return false;
    }
    return true;
  });

  /// [sourceId] regarde vers [targetId] et n'en est pas trop loin (canapé face à la télé…).
  factory HarmonyRule.facing(
    String sourceId,
    String targetId,
    String label, {
    double maxDistance = 450,
    double maxError = 35,
  }) => HarmonyRule(label, (c) {
    final s = c.byId(sourceId), t = c.byId(targetId);
    if (s == null || t == null) return false;
    final sp = s.placement!, tp = t.placement!;
    final dist = (sp.x - tp.x).abs() + (sp.z - tp.z).abs();
    return dist <= maxDistance && AutoLayout.facingError(sp, tp.x, tp.z) <= maxError;
  });

  /// Chaque meuble de [ids] est tout près de [targetId] et tourné vers lui (chaises autour d'une table).
  factory HarmonyRule.seatedAt(String targetId, List<String> ids, String label) => HarmonyRule(label, (c) {
    final t = c.byId(targetId);
    if (t == null) return false;
    final tp = t.placement!, te = t.halfExtents();
    for (final id in ids) {
      final i = c.byId(id);
      if (i == null) return false;
      final p = i.placement!;
      final near = (p.x - tp.x).abs() <= te.hx + 75 && (p.z - tp.z).abs() <= te.hz + 75;
      if (!near || AutoLayout.facingError(p, tp.x, tp.z) > 50) return false;
    }
    return true;
  });

  /// [id] est proche du centre de [targetId] (tapis sous le lit, table basse devant le canapé).
  factory HarmonyRule.near(String id, String targetId, String label, {double maxDistance = 100}) =>
      HarmonyRule(label, (c) {
        final a = c.byId(id), b = c.byId(targetId);
        if (a == null || b == null) return false;
        final ap = a.placement!, bp = b.placement!;
        return (ap.x - bp.x).abs() <= maxDistance && (ap.z - bp.z).abs() <= maxDistance;
      });
}

/// Résultat de l'évaluation d'une pièce aménagée.
class HarmonyReport {
  final List<({HarmonyRule rule, bool ok})> results;
  final int placed;
  final int total;

  const HarmonyReport(this.results, {required this.placed, required this.total});

  int get passed => results.where((r) => r.ok).length;
  bool get allPlaced => placed == total;
  bool get perfect => allPlaced && passed == results.length;
}

/// Un niveau du jeu en 3D : une pièce, ses portes et fenêtres, ses meubles et les règles à respecter.
class RoomChallenge {
  final int number;
  final String title;
  final String subtitle;
  final String style;
  final String roomType;
  final RoomSpace room;
  final List<RoomOpening> openings;
  final List<PlanItem> items;
  final List<HarmonyRule> rules;

  const RoomChallenge({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.style,
    required this.roomType,
    required this.room,
    required this.openings,
    required this.items,
    required this.rules,
  });

  int get parSeconds => 60 + items.length * 20;

  String get sizeLabel => '${(room.width / 100).toStringAsFixed(1)} × ${(room.length / 100).toStringAsFixed(1)} m';

  HarmonyReport evaluate(List<PlanItem> current) {
    final ctx = HarmonyContext(room, current, openings);
    return HarmonyReport(
      [for (final r in rules) (rule: r, ok: r.check(ctx))],
      placed: current.where((i) => i.isPlaced).length,
      total: items.length,
    );
  }
}

/// Calcul du score des niveaux 3D, séparé de l'écran pour être testé.
class ChallengeScoring {
  static const pointsPerItem = 100;
  static const pointsPerRule = 150;
  static const bonusPerSecond = 5;
  static const perfectBonus = 200;

  static int itemsPoints(HarmonyReport r) => r.placed * pointsPerItem;
  static int rulesPoints(HarmonyReport r) => r.passed * pointsPerRule;
  static int timeBonus(RoomChallenge c, int seconds) =>
      (c.parSeconds - seconds).clamp(0, c.parSeconds) * bonusPerSecond;
  static int perfect(HarmonyReport r) => r.perfect ? perfectBonus : 0;

  static int score(RoomChallenge c, HarmonyReport r, int seconds) =>
      (itemsPoints(r) + rulesPoints(r) + timeBonus(c, seconds) + perfect(r)).clamp(0, 100000);

  /// 3 étoiles : tout respecté dans le temps de référence ; 2 : au moins 70 % des règles ; sinon 1.
  static int stars(RoomChallenge c, HarmonyReport r, int seconds) {
    if (r.perfect && seconds <= c.parSeconds) return 3;
    if (r.results.isEmpty || r.passed >= (r.results.length * 0.7).ceil()) return 2;
    return 1;
  }
}

PlanItem _item(String id, String name, String category, double w, double d, double h) =>
    PlanItem(id: id, name: name, category: category, width: w, depth: d, height: h);

final List<RoomChallenge> kRoomChallenges = [
  RoomChallenge(
    number: 6,
    title: 'Le studio étudiant',
    subtitle: '3,0 × 3,5 m · 5 meubles',
    style: 'Moderne',
    roomType: 'Chambre',
    room: const RoomSpace(300, 350),
    openings: const [RoomOpening.door(WallSide.south, 70), RoomOpening.window(WallSide.north, 150)],
    items: [
      _item('lit', 'Lit 90', 'Lit', 90, 190, 60),
      _item('armoire', 'Armoire', 'Armoire', 80, 50, 190),
      _item('bureau', 'Bureau', 'Bureau', 100, 50, 75),
      _item('chaise', 'Chaise', 'Chaise', 40, 40, 85),
      _item('lampe', 'Lampe', 'Lampe', 30, 30, 110),
    ],
    rules: [
      HarmonyRule.backToWall('lit', 'Tête du lit contre un mur'),
      HarmonyRule.backToWall('armoire', 'Armoire contre un mur'),
      HarmonyRule.seatedAt('bureau', ['chaise'], 'Chaise face au bureau'),
      HarmonyRule.doorClear(),
      HarmonyRule.windowClear(),
    ],
  ),
  RoomChallenge(
    number: 7,
    title: 'La chambre parentale',
    subtitle: '4,0 × 4,5 m · 6 meubles',
    style: 'Scandinave',
    roomType: 'Chambre',
    room: const RoomSpace(400, 450),
    openings: const [RoomOpening.door(WallSide.west, 100), RoomOpening.window(WallSide.east, 225, width: 140)],
    items: [
      _item('lit', 'Grand lit', 'Lit', 160, 200, 60),
      _item('armoire', 'Grande armoire', 'Armoire', 180, 60, 220),
      _item('commode', 'Commode', 'Étagère', 100, 45, 90),
      _item('tapis', 'Tapis', 'Tapis', 200, 140, 2),
      _item('lampe1', 'Lampe de chevet', 'Lampe', 30, 30, 100),
      _item('lampe2', 'Lampe de chevet', 'Lampe', 30, 30, 100),
    ],
    rules: [
      HarmonyRule.backToWall('lit', 'Tête du lit contre un mur'),
      HarmonyRule.backToWall('armoire', 'Armoire contre un mur'),
      HarmonyRule.backToWall('commode', 'Commode contre un mur'),
      HarmonyRule.near('tapis', 'lit', 'Tapis sous le lit', maxDistance: 90),
      HarmonyRule.doorClear(),
      HarmonyRule.windowClear(),
    ],
  ),
  RoomChallenge(
    number: 8,
    title: 'Le salon',
    subtitle: '4,5 × 5,5 m · 6 meubles',
    style: 'Moderne',
    roomType: 'Salon',
    room: const RoomSpace(450, 550),
    openings: const [RoomOpening.door(WallSide.north, 100), RoomOpening.window(WallSide.east, 275, width: 160)],
    items: [
      _item('canape', 'Canapé 3 places', 'Canapé', 220, 90, 85),
      _item('tv', 'Meuble TV', 'Étagère', 160, 40, 55),
      _item('table', 'Table basse', 'Table', 100, 60, 40),
      _item('fauteuil', 'Fauteuil', 'Chaise', 70, 70, 85),
      _item('tapis', 'Grand tapis', 'Tapis', 240, 170, 2),
      _item('biblio', 'Bibliothèque', 'Étagère', 80, 30, 190),
    ],
    rules: [
      HarmonyRule.backToWall('canape', 'Canapé contre un mur'),
      HarmonyRule.backToWall('tv', 'Meuble TV contre un mur'),
      HarmonyRule.facing('canape', 'tv', 'Canapé face à la télé', maxDistance: 480),
      HarmonyRule.near('table', 'canape', 'Table basse devant le canapé', maxDistance: 170),
      HarmonyRule.doorClear(),
      HarmonyRule.windowClear(),
    ],
  ),
  RoomChallenge(
    number: 9,
    title: 'L\'open-space',
    subtitle: '5,5 × 6,0 m · 11 meubles',
    style: 'Industriel',
    roomType: 'Autre',
    room: const RoomSpace(550, 600),
    openings: const [
      RoomOpening.door(WallSide.south, 120),
      RoomOpening.window(WallSide.north, 150),
      RoomOpening.window(WallSide.north, 400),
    ],
    items: [
      _item('table', 'Table à manger', 'Table', 180, 90, 75),
      _item('c1', 'Chaise', 'Chaise', 45, 45, 90),
      _item('c2', 'Chaise', 'Chaise', 45, 45, 90),
      _item('c3', 'Chaise', 'Chaise', 45, 45, 90),
      _item('c4', 'Chaise', 'Chaise', 45, 45, 90),
      _item('bureau', 'Bureau', 'Bureau', 140, 60, 75),
      _item('cb', 'Chaise de bureau', 'Chaise', 50, 50, 95),
      _item('canape', 'Canapé', 'Canapé', 200, 90, 85),
      _item('etagere', 'Grande étagère', 'Étagère', 100, 35, 200),
      _item('plante', 'Plante', 'Décoration', 40, 40, 80),
      _item('lampe', 'Lampadaire', 'Lampe', 30, 30, 110),
    ],
    rules: [
      HarmonyRule.seatedAt('table', ['c1', 'c2', 'c3', 'c4'], '4 chaises autour de la table'),
      HarmonyRule.seatedAt('bureau', ['cb'], 'Chaise face au bureau'),
      HarmonyRule.backToWall('canape', 'Canapé contre un mur'),
      HarmonyRule.backToWall('etagere', 'Étagère contre un mur'),
      HarmonyRule.backToWall('bureau', 'Bureau contre un mur'),
      HarmonyRule.doorClear(),
      HarmonyRule.windowClear(),
    ],
  ),
];
