import 'package:decora/game/puzzle_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final level1 = kPuzzleLevels.first;

  test('3 niveaux avec de plus en plus de meubles', () {
    expect(kPuzzleLevels.map((l) => l.pieces.length), [3, 4, 6]);
    expect(kPuzzleLevels.map((l) => l.number), [1, 2, 3]);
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
    expect(slow, level1.pieces.length * PuzzleScoring.pointsPerPiece);
  });

  test('chaque erreur retire des points sans descendre sous zéro', () {
    final clean = PuzzleScoring.score(level: level1, seconds: 100, mistakes: 0);
    final errors = PuzzleScoring.score(level: level1, seconds: 100, mistakes: 2);
    expect(clean - errors, 2 * PuzzleScoring.penaltyPerMistake);
    expect(PuzzleScoring.score(level: level1, seconds: 100, mistakes: 500), 0);
  });

  test('le score reste dans la limite acceptée par le serveur', () {
    for (final level in kPuzzleLevels) {
      final best = PuzzleScoring.score(level: level, seconds: 0, mistakes: 0);
      expect(best, lessThanOrEqualTo(100000));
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
