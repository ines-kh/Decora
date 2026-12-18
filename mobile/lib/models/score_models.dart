/// Une ligne du classement (meilleur score par joueur).
class LeaderboardEntry {
  final String userId;
  final String name;
  final String? photoUrl;
  final int bestScore;
  final int games;

  const LeaderboardEntry({
    required this.userId,
    required this.name,
    this.photoUrl,
    required this.bestScore,
    required this.games,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> j) => LeaderboardEntry(
        userId: j['user_id'] as String? ?? '',
        name: (j['display_name'] as String?)?.trim().isNotEmpty == true ? j['display_name'] as String : 'Joueur',
        photoUrl: j['photo_url'] as String?,
        bestScore: (j['best_score'] as num?)?.toInt() ?? 0,
        games: (j['games'] as num?)?.toInt() ?? 0,
      );
}

/// Progression du joueur : meilleurs scores et étoiles par niveau, points d'expérience et parties.
class GameProgress {
  final Map<int, int> bestScore;
  final Map<int, int> bestStars;
  final int totalScore;
  final int games;

  const GameProgress({
    this.bestScore = const {},
    this.bestStars = const {},
    this.totalScore = 0,
    this.games = 0,
  });

  int get totalStars => bestStars.values.fold(0, (a, b) => a + b);

  bool cleared(int level) => bestScore.containsKey(level);

  /// Progression après une partie (le serveur fait le même calcul).
  GameProgress withResult({required int level, required int score, required int stars}) {
    final prevScore = bestScore[level] ?? 0;
    final prevStars = bestStars[level] ?? 0;
    return GameProgress(
      bestScore: {...bestScore, level: score > prevScore ? score : prevScore},
      bestStars: {...bestStars, level: stars > prevStars ? stars : prevStars},
      totalScore: totalScore + score,
      games: games + 1,
    );
  }

  factory GameProgress.fromJson(Map<String, dynamic> j) {
    final levels = (j['levels'] as List?) ?? const [];
    return GameProgress(
      bestScore: {for (final r in levels) (r['level'] as num).toInt(): (r['best_score'] as num).toInt()},
      bestStars: {for (final r in levels) (r['level'] as num).toInt(): (r['best_stars'] as num?)?.toInt() ?? 1},
      totalScore: (j['totalScore'] as num?)?.toInt() ?? 0,
      games: (j['games'] as num?)?.toInt() ?? 0,
    );
  }
}
