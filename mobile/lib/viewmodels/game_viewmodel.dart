import '../game/puzzle_models.dart';
import '../game/room_challenges.dart';
import '../game/rewards.dart';
import '../models/catalog_item.dart';
import '../models/score_models.dart';
import '../repositories/interfaces/catalog_repository.dart';
import '../repositories/interfaces/score_repository.dart';
import 'base_viewmodel.dart';

/// Ce qu'une partie terminée a rapporté.
class ScoreOutcome {
  /// Le score a-t-il bien été enregistré sur le serveur ?
  final bool saved;

  /// Trophées et badges débloqués par cette partie.
  final List<Reward> newRewards;

  /// Nouveau rang si la partie en a fait changer.
  final Rank? rankUp;

  const ScoreOutcome({required this.saved, this.newRewards = const [], this.rankUp});
}

/// Onglet Jeu : progression, récompenses 3D, classement et envoi des scores.
class GameViewModel extends BaseViewModel {
  final ScoreRepository _scores;
  final CatalogRepository _catalog;

  GameViewModel(this._scores, this._catalog);

  GameProgress progress = const GameProgress();
  List<LeaderboardEntry> leaderboard = [];

  /// Meubles du catalogue, par identifiant : donnent photo et modèle 3D des trophées.
  Map<int, CatalogItem> catalogById = {};
  bool loaded = false;

  Set<String> get unlockedIds => RewardsEngine.unlockedIds(progress);
  Rank get rank => RewardsEngine.rankFor(progress.totalScore);
  Rank? get nextRank => RewardsEngine.nextRank(progress.totalScore);
  double get rankProgress => RewardsEngine.rankProgress(progress.totalScore);

  int get trophiesUnlocked => RewardsEngine.trophies.where((r) => unlockedIds.contains(r.id)).length;

  /// Niveau 1 toujours ouvert ; les suivants s'ouvrent quand le précédent est réussi.
  bool isUnlocked(PuzzleLevel level) => level.number == 1 || progress.cleared(level.number - 1);

  /// Les niveaux 3D s'ouvrent après le premier niveau, puis un par un.
  bool isChallengeUnlocked(RoomChallenge c) =>
      c.number == kRoomChallenges.first.number ? progress.cleared(1) : progress.cleared(c.number - 1);

  CatalogItem? itemFor(Reward reward) => reward.catalogId == null ? null : catalogById[reward.catalogId];

  Future<void> load() async {
    final ok = await runBusy(() async {
      final results = await Future.wait([_scores.myProgress(), _scores.leaderboard()]);
      progress = results[0] as GameProgress;
      leaderboard = results[1] as List<LeaderboardEntry>;
    });
    if (ok) loaded = true;
    // Le catalogue ne sert qu'à illustrer les trophées : son absence n'empêche pas de jouer.
    try {
      final items = await _catalog.items();
      catalogById = {for (final i in items) i.id: i};
    } catch (_) {}
    safeNotify();
  }

  /// Enregistre la partie. Le joueur voit toujours son résultat, même si le serveur est injoignable.
  Future<ScoreOutcome> submitScore({
    required PuzzleLevel level,
    required int score,
    required int stars,
    required int seconds,
  }) => submitResult(levelNumber: level.number, score: score, stars: stars, seconds: seconds);

  /// Même chose pour n'importe quel niveau (puzzle 2D ou pièce 3D), désigné par son numéro.
  Future<ScoreOutcome> submitResult({
    required int levelNumber,
    required int score,
    required int stars,
    required int seconds,
  }) async {
    final before = progress;
    final after = before.withResult(level: levelNumber, score: score, stars: stars);
    progress = after;
    safeNotify();

    final ok = await runBusy(() => _scores.submit(level: levelNumber, score: score, stars: stars, durationS: seconds));
    if (ok) {
      try {
        leaderboard = await _scores.leaderboard();
      } catch (_) {}
      safeNotify();
    }
    return ScoreOutcome(
      saved: ok,
      newRewards: RewardsEngine.newlyUnlocked(before, after),
      rankUp: RewardsEngine.rankUp(before, after),
    );
  }
}
