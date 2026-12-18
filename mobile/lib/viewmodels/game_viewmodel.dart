import '../game/puzzle_models.dart';
import '../models/score_models.dart';
import '../repositories/interfaces/score_repository.dart';
import 'base_viewmodel.dart';

/// Menu du jeu : meilleurs scores du joueur, classement et envoi des scores.
class GameViewModel extends BaseViewModel {
  final ScoreRepository _repo;

  GameViewModel(this._repo);

  Map<int, int> best = {};
  List<LeaderboardEntry> leaderboard = [];
  bool loaded = false;

  /// Niveau 1 toujours ouvert ; les suivants s'ouvrent quand le précédent est réussi.
  bool isUnlocked(PuzzleLevel level) => level.number == 1 || best.containsKey(level.number - 1);

  Future<void> load() async {
    final ok = await runBusy(() async {
      final results = await Future.wait([_repo.myBest(), _repo.leaderboard()]);
      best = results[0] as Map<int, int>;
      leaderboard = results[1] as List<LeaderboardEntry>;
    });
    if (ok) loaded = true;
    safeNotify();
  }

  /// Enregistre le score. Retourne false si le serveur est injoignable :
  /// le joueur voit quand même son résultat.
  Future<bool> submitScore({required PuzzleLevel level, required int score, required int seconds}) async {
    final previous = best[level.number] ?? 0;
    if (score > previous) best = {...best, level.number: score};
    safeNotify();
    final ok = await runBusy(() => _repo.submit(level: level.number, score: score, durationS: seconds));
    if (ok) {
      try {
        leaderboard = await _repo.leaderboard();
      } catch (_) {}
      safeNotify();
    }
    return ok;
  }
}
