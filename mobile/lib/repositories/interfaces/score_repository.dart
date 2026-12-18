import '../../models/score_models.dart';

/// Scores du jeu (base MySQL, servis par le backend).
abstract class ScoreRepository {
  Future<void> submit({required int level, required int score, required int stars, required int durationS});

  /// Progression du joueur connecté : meilleurs scores, étoiles, points et parties.
  Future<GameProgress> myProgress();

  Future<List<LeaderboardEntry>> leaderboard({int? level});
}
