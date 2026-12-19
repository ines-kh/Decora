import 'package:decora/game/puzzle_models.dart';
import 'package:decora/models/catalog_item.dart';
import 'package:decora/models/score_models.dart';
import 'package:decora/repositories/interfaces/catalog_repository.dart';
import 'package:decora/repositories/interfaces/score_repository.dart';
import 'package:decora/viewmodels/game_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

class _Scores implements ScoreRepository {
  bool fail = false;
  final List<(int, int, int, int)> sent = [];
  GameProgress mine = const GameProgress();

  @override
  Future<void> submit({required int level, required int score, required int stars, required int durationS}) async {
    if (fail) throw Exception('hors ligne');
    sent.add((level, score, stars, durationS));
  }

  @override
  Future<GameProgress> myProgress() async => mine;

  @override
  Future<List<LeaderboardEntry>> leaderboard({int? level}) async => const [
    LeaderboardEntry(userId: 'u1', name: 'Ines', bestScore: 800, games: 3),
  ];
}

class _Catalog implements CatalogRepository {
  bool fail = false;

  @override
  Future<List<CatalogCategory>> categories() async => const [];

  @override
  Future<List<CatalogItem>> items({int? categoryId, String? query}) async {
    if (fail) throw Exception('hors ligne');
    return const [
      CatalogItem(
        id: 5,
        name: 'Lanterne rétro',
        description: '',
        price: 75,
        widthCm: 1,
        depthCm: 1,
        heightCm: 1,
        style: 'Bohème',
        categoryId: 1,
        category: 'Lampe',
        model3dUrl: 'https://exemple.test/lantern.glb',
      ),
    ];
  }
}

GameViewModel _vm({_Scores? scores, _Catalog? catalog}) => GameViewModel(scores ?? _Scores(), catalog ?? _Catalog());

void main() {
  test('le niveau 1 est ouvert, les suivants demandent de réussir le précédent', () async {
    final vm = _vm();
    expect(vm.isUnlocked(kPuzzleLevels[0]), isTrue);
    expect(vm.isUnlocked(kPuzzleLevels[1]), isFalse);

    final repo = _Scores()
      ..mine = const GameProgress(bestScore: {1: 500}, bestStars: {1: 2}, totalScore: 500, games: 1);
    final vm2 = _vm(scores: repo);
    await vm2.load();
    expect(vm2.isUnlocked(kPuzzleLevels[1]), isTrue);
    expect(vm2.isUnlocked(kPuzzleLevels[2]), isFalse);
  });

  test('charge la progression, le classement et les meubles des trophées', () async {
    final repo = _Scores()
      ..mine = const GameProgress(bestScore: {1: 640}, bestStars: {1: 2}, totalScore: 640, games: 1);
    final vm = _vm(scores: repo);
    await vm.load();
    expect(vm.progress.bestScore[1], 640);
    expect(vm.leaderboard.single.name, 'Ines');
    expect(vm.loaded, isTrue);
    expect(vm.catalogById[5]?.name, 'Lanterne rétro');
    expect(vm.rank.title, 'Décorateur');
    expect(vm.trophiesUnlocked, 1, reason: 'la lanterne (niveau 1 terminé)');
  });

  test('un catalogue injoignable n\'empêche pas de jouer', () async {
    final vm = _vm(catalog: _Catalog()..fail = true);
    await vm.load();
    expect(vm.loaded, isTrue);
    expect(vm.catalogById, isEmpty);
  });

  test('envoie le score avec ses étoiles et débloque trophées et niveau suivant', () async {
    final repo = _Scores();
    final vm = _vm(scores: repo);
    final outcome = await vm.submitScore(level: kPuzzleLevels[0], score: 750, stars: 2, seconds: 22);
    expect(outcome.saved, isTrue);
    expect(repo.sent.single, (1, 750, 2, 22));
    expect(outcome.newRewards.map((r) => r.id), containsAll(['lantern', 'first-steps']));
    expect(outcome.rankUp?.title, 'Décorateur', reason: '750 points dépassent 500');
    expect(vm.progress.bestStars[1], 2);
    expect(vm.isUnlocked(kPuzzleLevels[1]), isTrue);
  });

  test('rejouer le même niveau ne redonne pas les mêmes récompenses', () async {
    final vm = _vm();
    await vm.submitScore(level: kPuzzleLevels[0], score: 700, stars: 1, seconds: 30);
    final second = await vm.submitScore(level: kPuzzleLevels[0], score: 650, stars: 1, seconds: 30);
    expect(second.newRewards, isEmpty);
    expect(second.rankUp, isNull);
    expect(vm.progress.bestScore[1], 700, reason: 'le record est conservé');
  });

  test('hors ligne : le résultat est gardé mais l\'envoi échoue proprement', () async {
    final vm = _vm(scores: _Scores()..fail = true);
    final outcome = await vm.submitScore(level: kPuzzleLevels[0], score: 600, stars: 1, seconds: 30);
    expect(outcome.saved, isFalse);
    expect(vm.errorMessage, isNotNull);
    expect(vm.progress.bestScore[1], 600);
    expect(outcome.newRewards, isNotEmpty, reason: 'le joueur voit quand même ce qu\'il a gagné');
  });
}
