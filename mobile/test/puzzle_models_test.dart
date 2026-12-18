import 'package:decora/game/puzzle_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final level1 = kPuzzleLevels.first;

  test('3 niveaux avec de plus en plus de meubles', () {
    expect(kPuzzleLevels.map((l) => l.pieces.length), [3, 4, 6, 6, 6]);
    expect(kPuzzleLevels.map((l) => l.number), [1, 2, 3, 4, 5]);
  });

  test('les identifiants de meubles sont uniques dans un niveau', () {
    for (final level in kPuzzleLevels) {
      final ids = level.pieces.map((p) => p.id).toSet();
      expect(ids.length, level.pieces.length, reason: 'niveau ${level.number}');
    }
  });

  test('tous les emplacements restent dans la pièce', () {
    for (final level in kPuzzleLevels) {
      for (final p in level.pieces) {
        expect(p.x - p.w / 2, greaterThanOrEqualTo(-0.001), reason: '${p.id} déborde à gauche');
        expect(p.x + p.w / 2, lessThanOrEqualTo(1.001), reason: '${p.id} déborde à droite');
        expect(p.y - p.h / 2, greaterThanOrEqualTo(-0.001), reason: '${p.id} déborde en haut');
        expect(p.y + p.h / 2, lessThanOrEqualTo(1.001), reason: '${p.id} déborde en bas');
      }
    }
  });

  test('le score récompense la rapidité', () {
    final fast = PuzzleScoring.score(level: level1, seconds: 5, mistakes: 0);
    final slow = PuzzleScoring.score(level: level1, seconds: 120, mistakes: 0);
    expect(fast, greaterThan(slow));
    expect(slow, level1.pieces.length * PuzzleScoring.pointsPerPiece + PuzzleScoring.perfectBonus);
  });

  test('un niveau sans erreur rapporte une prime', () {
    final clean = PuzzleScoring.score(level: level1, seconds: 100, mistakes: 0);
    final oneMistake = PuzzleScoring.score(level: level1, seconds: 100, mistakes: 1);
    expect(clean - oneMistake, PuzzleScoring.perfectBonus + PuzzleScoring.penaltyPerMistake);
  });

  test('chaque erreur retire des points sans descendre sous zéro', () {
    final one = PuzzleScoring.score(level: level1, seconds: 100, mistakes: 1);
    final three = PuzzleScoring.score(level: level1, seconds: 100, mistakes: 3);
    expect(one - three, 2 * PuzzleScoring.penaltyPerMistake);
    expect(PuzzleScoring.score(level: level1, seconds: 100, mistakes: 500), 0);
  });

  test('le score reste dans la limite acceptée par le serveur', () {
    for (final level in kPuzzleLevels) {
      final best = PuzzleScoring.score(level: level, seconds: 0, mistakes: 0);
      expect(best, lessThanOrEqualTo(100000));
    }
  });

  test('le détail du score s\'additionne au score final', () {
    for (final seconds in [0, 30, 500]) {
      for (final mistakes in [0, 2, 9]) {
        final b = PuzzleScoring.breakdown(level: level1, seconds: seconds, mistakes: mistakes);
        expect(b.total, PuzzleScoring.score(level: level1, seconds: seconds, mistakes: mistakes));
        expect(b.perfect, mistakes == 0 ? PuzzleScoring.perfectBonus : 0);
        expect(b.penalty, mistakes * PuzzleScoring.penaltyPerMistake);
      }
    }
  });

  test('aucun emplacement n\'en chevauche un autre dans un niveau', () {
    for (final level in kPuzzleLevels) {
      for (var i = 0; i < level.pieces.length; i++) {
        for (var j = i + 1; j < level.pieces.length; j++) {
          final a = level.pieces[i], b = level.pieces[j];
          final overlapX = (a.x - b.x).abs() < (a.w + b.w) / 2;
          final overlapY = (a.y - b.y).abs() < (a.h + b.h) / 2;
          expect(overlapX && overlapY, isFalse, reason: 'niveau ${level.number} : ${a.id} chevauche ${b.id}');
        }
      }
    }
  });

  test('étoiles : 3 pour une partie parfaite et rapide, 1 sinon', () {
    expect(PuzzleScoring.stars(level: level1, seconds: 5, mistakes: 0), 3);
    expect(PuzzleScoring.stars(level: level1, seconds: level1.parSeconds, mistakes: 2), 2);
    expect(PuzzleScoring.stars(level: level1, seconds: 500, mistakes: 9), 1);
  });

  test('détection de l\'emplacement', () {
    expect(PuzzleScoring.isSnapped(10, 30), isTrue);
    expect(PuzzleScoring.isSnapped(45, 30), isFalse);
  });
}
