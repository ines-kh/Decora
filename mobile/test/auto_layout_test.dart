import 'package:decora/planner/auto_layout.dart';
import 'package:decora/planner/layout.dart';
import 'package:decora/planner/openings.dart';
import 'package:flutter_test/flutter_test.dart';

PlanItem _i(String id, String category, double w, double d, [double h = 80]) =>
    PlanItem(id: id, name: id, category: category, width: w, depth: d, height: h);

List<PlanItem> _apply(List<PlanItem> items, Map<String, Placement> layout) => [
  for (final i in items) layout.containsKey(i.id) ? i.withPlacement(layout[i.id]) : i,
];

void main() {
  const room = RoomSpace(400, 500);
  final bedroom = [
    _i('lit', 'Lit', 160, 200, 100),
    _i('armoire', 'Armoire', 100, 55, 200),
    _i('bureau', 'Bureau', 110, 55),
    _i('chaise', 'Chaise', 45, 45, 90),
    _i('tapis', 'Tapis', 160, 110, 2),
    _i('lampe', 'Lampe', 30, 30, 150),
  ];

  test('tous les meubles sont placés, dans la pièce et sans chevauchement', () {
    final layout = AutoLayout.arrange(room, bedroom);
    expect(layout.keys, containsAll(bedroom.map((i) => i.id)));
    expect(LayoutEngine.isValid(room, _apply(bedroom, layout)), isTrue);
  });

  test('le lit et l\'armoire ont le dos contre un mur', () {
    final layout = AutoLayout.arrange(room, bedroom);
    for (final id in ['lit', 'armoire']) {
      final item = bedroom.firstWhere((i) => i.id == id);
      final p = layout[id]!;
      final e = item.halfExtents(p.rotationDeg);
      final gaps = [p.x - e.hx, room.width - p.x - e.hx, p.z - e.hz, room.length - p.z - e.hz];
      expect(gaps.reduce((a, b) => a < b ? a : b), lessThan(1), reason: id);
    }
  });

  test('la lampe est dans un coin', () {
    final p = AutoLayout.arrange(room, bedroom)['lampe']!;
    expect(p.x < 60 || p.x > 340, isTrue);
    expect(p.z < 60 || p.z > 440, isTrue);
  });

  test('la chaise est près du bureau', () {
    final layout = AutoLayout.arrange(room, bedroom);
    final c = layout['chaise']!, b = layout['bureau']!;
    expect((c.x - b.x).abs() + (c.z - b.z).abs(), lessThan(130));
  });

  test('la zone devant la porte reste libre', () {
    const door = RoomOpening.door(WallSide.south, 200);
    final layout = AutoLayout.arrange(room, bedroom, openings: const [door]);
    final zone = door.clearance(room);
    for (final i in bedroom.where((i) => !i.isRug)) {
      final p = layout[i.id];
      if (p == null) continue;
      final e = i.halfExtents(p.rotationDeg);
      final inside = p.x + e.hx > zone.x0 && p.x - e.hx < zone.x1 && p.z + e.hz > zone.z0 && p.z - e.hz < zone.z1;
      expect(inside, isFalse, reason: i.id);
    }
  });

  test('un meuble trop grand pour la pièce est ignoré sans planter', () {
    final layout = AutoLayout.arrange(const RoomSpace(150, 150), [
      _i('geant', 'Lit', 300, 300),
      _i('petit', 'Chaise', 40, 40),
    ]);
    expect(layout.containsKey('geant'), isFalse);
    expect(layout.containsKey('petit'), isTrue);
  });

  test('on peut garder les meubles déjà placés', () {
    final fixed = _i('lit', 'Lit', 160, 200, 100).withPlacement(const Placement(200, 250));
    final layout = AutoLayout.arrange(room, [fixed, _i('armoire', 'Armoire', 100, 55, 200)], keepPlaced: true);
    expect(layout.containsKey('lit'), isFalse);
    expect(LayoutEngine.isValid(room, _apply([fixed, _i('armoire', 'Armoire', 100, 55, 200)], layout)), isTrue);
  });
}
