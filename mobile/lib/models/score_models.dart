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
