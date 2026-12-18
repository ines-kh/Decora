import 'package:decora/game/puzzle_models.dart';
import 'package:decora/models/score_models.dart';
import 'package:decora/repositories/interfaces/score_repository.dart';
import 'package:decora/viewmodels/game_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

class _Scores implements ScoreRepository {
  bool fail = false;
  final List<(int, int, int)> sent = [];
  Map<int, int> mine = {};

  @override
  Future<void> submit({required int level, required int score, required int durationS}) async {
    if (fail) throw Exception('hors ligne');
    sent.add((level, score, durationS));
  }

  @override
  Future<Map<int, int>> myBest() async => mine;

  @override
  Future<List<LeaderboardEntry>> leaderboard({int? level}) async => const [
        LeaderboardEntry(userId: 'u1', name: 'Ines', bestScore: 800, games: 3),
      ];
}

void main() {
  test('le niveau 1 est ouvert, les suivants demandent de réussir le précédent', () async {
    final vm = GameViewModel(_Scores());
    expect(vm.isUnlocked(kPuzzleLevels[0]), isTrue);
    expect(vm.isUnlocked(kPuzzleLevels[1]), isFalse);

    final repo = _Scores()..mine = {1: 500};
    final vm2 = GameViewModel(repo);
    await vm2.load();
    expect(vm2.isUnlocked(kPuzzleLevels[1]), isTrue);
    expect(vm2.isUnlocked(kPuzzleLevels[2]), isFalse);
  });

  test('charge les meilleurs scores et le classement', () async {
    final vm = GameViewModel(_Scores()..mine = {1: 640});
    await vm.load();
    expect(vm.best[1], 640);
    expect(vm.leaderboard.single.name, 'Ines');
    expect(vm.loaded, isTrue);
  });

  test('envoie le score au serveur et débloque le niveau suivant', () async {
    final repo = _Scores();
    final vm = GameViewModel(repo);
    final ok = await vm.submitScore(level: kPuzzleLevels[0], score: 750, seconds: 22);
    expect(ok, isTrue);
    expect(repo.sent.single, (1, 750, 22));
    expect(vm.best[1], 750);
    expect(vm.isUnlocked(kPuzzleLevels[1]), isTrue);
  });

  test('un moins bon score ne remplace pas le record', () async {
    final vm = GameViewModel(_Scores()..mine = {1: 900});
    await vm.load();
    await vm.submitScore(level: kPuzzleLevels[0], score: 400, seconds: 50);
    expect(vm.best[1], 900);
  });

  test('hors ligne : le résultat est gardé mais l\'envoi échoue proprement', () async {
    final vm = GameViewModel(_Scores()..fail = true);
    final ok = await vm.submitScore(level: kPuzzleLevels[0], score: 600, seconds: 30);
    expect(ok, isFalse);
    expect(vm.errorMessage, isNotNull);
    expect(vm.best[1], 600);
  });
}
