import 'package:decora/game/puzzle_models.dart';
import 'package:decora/game/rewards.dart';
import 'package:decora/models/score_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const empty = GameProgress();

  test('le catalogue de récompenses : 10 trophées 3D, tous différents, et des badges', () {
    expect(RewardsEngine.trophies.length, 10);
    expect(RewardsEngine.trophies.map((r) => r.catalogId).toSet().length, 10);
    expect(RewardsEngine.badges, isNotEmpty);
    expect(kRewards.map((r) => r.id).toSet().length, kRewards.length, reason: 'identifiants uniques');
  });

  test('aucune récompense au départ', () {
    expect(RewardsEngine.unlockedIds(empty), isEmpty);
  });

  test('terminer le niveau 1 débloque la lanterne et « Premiers pas »', () {
    final p = empty.withResult(level: 1, score: 600, stars: 1);
    final ids = RewardsEngine.unlockedIds(p);
    expect(ids, containsAll(['lantern', 'first-steps']));
    expect(ids, isNot(contains('chair')));
  });

  test('3 étoiles sur un niveau débloquent le renard et « Sans faute »', () {
    final p = empty.withResult(level: 1, score: 900, stars: 3);
    expect(RewardsEngine.unlockedIds(p), containsAll(['fox', 'flawless']));
  });

  test('les récompenses nouvellement gagnées sont la différence entre avant et après', () {
    final before = empty.withResult(level: 1, score: 600, stars: 1);
    final after = before.withResult(level: 2, score: 700, stars: 1);
    final news = RewardsEngine.newlyUnlocked(before, after).map((r) => r.id);
    expect(news, ['chair']);
    expect(RewardsEngine.newlyUnlocked(after, after), isEmpty);
  });

  test('le meilleur score et les meilleures étoiles ne baissent jamais', () {
    final p = empty.withResult(level: 1, score: 900, stars: 3).withResult(level: 1, score: 300, stars: 1);
    expect(p.bestScore[1], 900);
    expect(p.bestStars[1], 3);
    expect(p.totalScore, 1200, reason: 'les points d\'expérience s\'additionnent');
    expect(p.games, 2);
  });

  test('l\'avancement vers un objectif est borné entre 0 et 1', () {
    const rule = TotalStars(10);
    final p = empty.withResult(level: 1, score: 100, stars: 3).withResult(level: 2, score: 100, stars: 2);
    expect(rule.progress(p), closeTo(0.5, 0.001));
    expect(rule.progressText(p), '5 / 10 étoiles');
    expect(rule.progress(const GameProgress(bestStars: {1: 3, 2: 3, 3: 3, 4: 3, 5: 3})), 1);
  });

  test('3 étoiles sur les 5 niveaux débloquent le canapé légendaire', () {
    var p = empty;
    for (final l in kPuzzleLevels) {
      p = p.withResult(level: l.number, score: 900, stars: 3);
    }
    expect(p.totalStars, 15);
    expect(RewardsEngine.unlockedIds(p), containsAll(['velvet-sofa', 'fridge', 'desk-lamp', 'iridescent-lamp']));
  });

  test('les rangs montent avec les points d\'expérience', () {
    expect(RewardsEngine.rankFor(0).title, 'Apprenti déco');
    expect(RewardsEngine.rankFor(499).title, 'Apprenti déco');
    expect(RewardsEngine.rankFor(500).title, 'Décorateur');
    expect(RewardsEngine.rankFor(99999).title, 'Maître Decora');
    expect(RewardsEngine.nextRank(99999), isNull);
    expect(RewardsEngine.rankProgress(250), closeTo(0.5, 0.001));
    expect(RewardsEngine.rankProgress(99999), 1);
  });

  test('un changement de rang est détecté', () {
    final before = const GameProgress(totalScore: 450);
    final after = before.withResult(level: 1, score: 100, stars: 1);
    expect(RewardsEngine.rankUp(before, after)?.title, 'Décorateur');
    expect(RewardsEngine.rankUp(after, after.withResult(level: 1, score: 10, stars: 1)), isNull);
  });

  test('lecture de la réponse du serveur', () {
    final p = GameProgress.fromJson({
      'levels': [
        {'level': 1, 'best_score': 850, 'best_stars': 1},
        {'level': 2, 'best_score': 910, 'best_stars': 3},
      ],
      'totalScore': 2160,
      'games': 3,
    });
    expect(p.bestScore, {1: 850, 2: 910});
    expect(p.totalStars, 4);
    expect(p.totalScore, 2160);
    expect(p.games, 3);
  });
}
