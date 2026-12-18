import 'package:decora/game/room_challenges.dart';
import 'package:decora/planner/auto_layout.dart';
import 'package:decora/planner/layout.dart';
import 'package:flutter_test/flutter_test.dart';

/// Solutions de référence écrites à la main pour les niveaux où le joueur doit penser aux relations entre meubles.
const _reference = <int, Map<String, Placement>>{
  8: {
    'tv': Placement(20, 275, 90),
    'canape': Placement(405, 275, 270),
    'table': Placement(300, 275, 270),
    'fauteuil': Placement(250, 130, 90),
    'tapis': Placement(300, 275),
    'biblio': Placement(100, 535, 180),
  },
  9: {
    'etagere': Placement(17.5, 300, 90),
    'canape': Placement(505, 300, 270),
    'bureau': Placement(30, 450, 90),
    'cb': Placement(95, 450, 270),
    'table': Placement(300, 300),
    'c1': Placement(300, 230),
    'c2': Placement(300, 370, 180),
    'c3': Placement(185, 300, 90),
    'c4': Placement(415, 300, 270),
    'plante': Placement(500, 40),
    'lampe': Placement(30, 570),
  },
};

List<PlanItem> _solved(RoomChallenge c) {
  final layout = _reference[c.number] ?? AutoLayout.arrange(c.room, c.items, openings: c.openings);
  return [for (final i in c.items) layout.containsKey(i.id) ? i.withPlacement(layout[i.id]) : i];
}

void main() {
  for (final c in kRoomChallenges) {
    group('niveau ${c.number} · ${c.title}', () {
      test('tous les meubles tiennent dans la pièce sans se chevaucher', () {
        final items = _solved(c);
        expect(items.every((i) => i.isPlaced), isTrue, reason: 'un meuble ne tient pas');
        expect(LayoutEngine.isValid(c.room, items), isTrue);
      });

      test('il est possible de respecter toutes les règles', () {
        final report = c.evaluate(_solved(c));
        final failed = [
          for (final r in report.results)
            if (!r.ok) r.rule.label,
        ];
        expect(failed, isEmpty, reason: 'règles non respectées : $failed');
      });

      test('une pièce vide ne valide aucune règle de placement', () {
        final report = c.evaluate(c.items);
        expect(report.placed, 0);
        expect(report.perfect, isFalse);
      });
    });
  }

  test('les niveaux ont des dimensions différentes et se suivent', () {
    expect(kRoomChallenges.map((c) => c.number), [6, 7, 8, 9]);
    expect(kRoomChallenges.map((c) => c.sizeLabel).toSet(), hasLength(kRoomChallenges.length));
  });

  group('score', () {
    final c = kRoomChallenges.first;

    test('une pièce parfaite et rapide donne 3 étoiles et le bonus', () {
      final r = c.evaluate(_solved(c));
      expect(ChallengeScoring.stars(c, r, 10), 3);
      expect(ChallengeScoring.perfect(r), 200);
      expect(ChallengeScoring.score(c, r, 10), 5 * 100 + r.results.length * 150 + (c.parSeconds - 10) * 5 + 200);
    });

    test('trop lent : 2 étoiles seulement', () {
      expect(ChallengeScoring.stars(c, c.evaluate(_solved(c)), c.parSeconds + 30), 2);
    });

    test('meubles posés n\'importe comment : 1 étoile', () {
      final messy = [for (final i in c.items) i.withPlacement(const Placement(150, 175, 45))];
      final r = c.evaluate(messy);
      expect(r.perfect, isFalse);
      expect(ChallengeScoring.stars(c, r, 20), 1);
    });

    test('plus on respecte de règles, plus le score est haut', () {
      final good = c.evaluate(_solved(c));
      final bad = c.evaluate([for (final i in c.items) i.withPlacement(const Placement(150, 175, 45))]);
      expect(ChallengeScoring.score(c, good, 60), greaterThan(ChallengeScoring.score(c, bad, 60)));
    });
  });
}
