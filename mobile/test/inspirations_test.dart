import 'package:decora/inspiration/inspirations.dart';
import 'package:decora/planner/layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final s in kInspirations) {
    test('${s.title} : rien ne sort de la pièce, ne se chevauche ni ne bloque la porte', () {
      final items = s.planItems();
      expect(LayoutEngine.isValid(s.room, items), isTrue, reason: _problems(s));
      for (final door in s.openings.where((o) => o.isDoor)) {
        final z = door.clearance(s.room);
        for (final i in items.where((i) => !i.isRug)) {
          final e = i.halfExtents(), p = i.placement!;
          final blocks = p.x + e.hx > z.x0 && p.x - e.hx < z.x1 && p.z + e.hz > z.z0 && p.z - e.hz < z.z1;
          expect(blocks, isFalse, reason: '${i.name} devant la porte');
        }
      }
      expect(s.budget, greaterThan(0));
      expect(s.title.length, lessThanOrEqualTo(40), reason: 'limite des règles Firestore');
    });
  }

  test('chaque catégorie a au moins deux exemples et les identifiants sont uniques', () {
    for (final c in InspirationCategory.values) {
      expect(kInspirations.where((s) => s.category == c).length, greaterThanOrEqualTo(2), reason: c.label);
    }
    expect(kInspirations.map((s) => s.id).toSet().length, kInspirations.length);
  });
}

String _problems(Inspiration s) {
  final items = s.planItems();
  final out = <String>[];
  for (final a in items) {
    final e = a.halfExtents(), p = a.placement!;
    if (p.x - e.hx < -0.5 || p.x + e.hx > s.room.width + 0.5 || p.z - e.hz < -0.5 || p.z + e.hz > s.room.length + 0.5) {
      out.add('${a.name} dépasse');
    }
    for (final b in items) {
      if (a.id.compareTo(b.id) < 0 && LayoutEngine.overlaps(a, p, b)) out.add('${a.name} / ${b.name}');
    }
  }
  return out.join(', ');
}
