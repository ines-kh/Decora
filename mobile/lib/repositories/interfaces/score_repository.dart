import '../../models/score_models.dart';

/// Scores du jeu (base MySQL, servis par le backend).
abstract class ScoreRepository {
  Future<void> submit({required int level, required int score, required int durationS});

  /// Meilleur score par niveau du joueur connecté : {niveau: score}.
  Future<Map<int, int>> myBest();

  Future<List<LeaderboardEntry>> leaderboard({int? level});
}
