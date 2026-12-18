import '../models/score_models.dart';

/// Rareté d'un trophée : plus elle est haute, plus il est difficile à obtenir.
enum Rarity {
  common('Commun'),
  rare('Rare'),
  epic('Épique'),
  legendary('Légendaire');

  final String label;
  const Rarity(this.label);
}

/// Condition de déblocage d'une récompense, calculée à partir de la progression.
sealed class UnlockRule {
  const UnlockRule();

  bool isMet(GameProgress p) => progress(p) >= 1;

  /// Avancement entre 0 et 1.
  double progress(GameProgress p);

  /// Phrase qui explique comment l'obtenir.
  String get hint;

  /// « 3 / 5 étoiles »
  String progressText(GameProgress p);
}

class ClearLevel extends UnlockRule {
  final int level;
  const ClearLevel(this.level);

  @override
  double progress(GameProgress p) => p.cleared(level) ? 1 : 0;
  @override
  String get hint => 'Termine le niveau $level';
  @override
  String progressText(GameProgress p) => p.cleared(level) ? 'Niveau réussi' : 'Niveau $level à terminer';
}

class TotalStars extends UnlockRule {
  final int count;
  const TotalStars(this.count);

  @override
  double progress(GameProgress p) => (p.totalStars / count).clamp(0, 1).toDouble();
  @override
  String get hint => 'Gagne $count étoiles au total';
  @override
  String progressText(GameProgress p) => '${p.totalStars.clamp(0, count)} / $count étoiles';
}

class GamesPlayed extends UnlockRule {
  final int count;
  const GamesPlayed(this.count);

  @override
  double progress(GameProgress p) => (p.games / count).clamp(0, 1).toDouble();
  @override
  String get hint => count == 1 ? 'Joue une partie' : 'Joue $count parties';
  @override
  String progressText(GameProgress p) => '${p.games.clamp(0, count)} / $count parties';
}

class TotalScore extends UnlockRule {
  final int points;
  const TotalScore(this.points);

  @override
  double progress(GameProgress p) => (p.totalScore / points).clamp(0, 1).toDouble();
  @override
  String get hint => 'Cumule $points points';
  @override
  String progressText(GameProgress p) => '${p.totalScore.clamp(0, points)} / $points points';
}

/// Obtenir les trois étoiles sur au moins un niveau.
class PerfectLevel extends UnlockRule {
  const PerfectLevel();

  @override
  double progress(GameProgress p) => p.bestStars.values.any((s) => s >= 3) ? 1 : 0;
  @override
  String get hint => 'Réussis un niveau avec 3 étoiles';
  @override
  String progressText(GameProgress p) => progress(p) >= 1 ? 'Niveau parfait' : 'Aucun niveau à 3 étoiles';
}

/// Une récompense : trophée 3D (lié à un meuble du catalogue) ou badge.
class Reward {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final Rarity rarity;
  final UnlockRule rule;

  /// Identifiant du meuble du catalogue dont on gagne le modèle 3D (null pour un badge).
  final int? catalogId;

  const Reward({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.rarity,
    required this.rule,
    this.catalogId,
  });

  bool get isTrophy => catalogId != null;
}

/// Les 10 trophées 3D (un par meuble du catalogue) et les badges.
const kRewards = <Reward>[
  Reward(
    id: 'lantern',
    title: 'Lanterne rétro',
    emoji: '🏮',
    rarity: Rarity.common,
    catalogId: 5,
    description: 'Ta première lumière : tu as terminé la chambre.',
    rule: ClearLevel(1),
  ),
  Reward(
    id: 'chair',
    title: 'Chaise Sheen',
    emoji: '🪑',
    rarity: Rarity.common,
    catalogId: 1,
    description: 'Le salon est aménagé, assieds-toi !',
    rule: ClearLevel(2),
  ),
  Reward(
    id: 'desk-lamp',
    title: 'Lampe de bureau',
    emoji: '💡',
    rarity: Rarity.rare,
    catalogId: 6,
    description: 'Une belle idée : 5 étoiles récoltées.',
    rule: TotalStars(5),
  ),
  Reward(
    id: 'armchair',
    title: 'Fauteuil Damask',
    emoji: '🛋️',
    rarity: Rarity.rare,
    catalogId: 2,
    description: 'Le bureau n’a plus de secret pour toi.',
    rule: ClearLevel(3),
  ),
  Reward(
    id: 'camera',
    title: 'Appareil photo vintage',
    emoji: '📷',
    rarity: Rarity.rare,
    catalogId: 9,
    description: 'Souvenir de tes 5 parties.',
    rule: GamesPlayed(5),
  ),
  Reward(
    id: 'fox',
    title: 'Renard décoratif',
    emoji: '🦊',
    rarity: Rarity.epic,
    catalogId: 10,
    description: 'Le trophée des joueurs parfaits (modèle animé).',
    rule: PerfectLevel(),
  ),
  Reward(
    id: 'iridescent-lamp',
    title: 'Lampe irisée',
    emoji: '🔮',
    rarity: Rarity.epic,
    catalogId: 7,
    description: 'Elle brille comme tes 10 étoiles.',
    rule: TotalStars(10),
  ),
  Reward(
    id: 'fridge',
    title: 'Réfrigérateur vitrine',
    emoji: '🧊',
    rarity: Rarity.epic,
    catalogId: 8,
    description: 'La cuisine est impeccable.',
    rule: ClearLevel(4),
  ),
  Reward(
    id: 'leather-sofa',
    title: 'Canapé Bois & Cuir',
    emoji: '🛋️',
    rarity: Rarity.legendary,
    catalogId: 4,
    description: 'Réservé aux grands décorateurs : 5 000 points.',
    rule: TotalScore(5000),
  ),
  Reward(
    id: 'velvet-sofa',
    title: 'Canapé Velvet Glam',
    emoji: '👑',
    rarity: Rarity.legendary,
    catalogId: 3,
    description: 'Le trésor ultime : 3 étoiles sur les 5 niveaux.',
    rule: TotalStars(15),
  ),
  Reward(
    id: 'first-steps',
    title: 'Premiers pas',
    emoji: '👣',
    rarity: Rarity.common,
    description: 'Ta première partie.',
    rule: GamesPlayed(1),
  ),
  Reward(
    id: 'flawless',
    title: 'Sans faute',
    emoji: '🎯',
    rarity: Rarity.rare,
    description: 'Un niveau à 3 étoiles.',
    rule: PerfectLevel(),
  ),
  Reward(
    id: 'marathon',
    title: 'Marathonien',
    emoji: '🏃',
    rarity: Rarity.rare,
    description: '10 parties jouées.',
    rule: GamesPlayed(10),
  ),
  Reward(
    id: 'point-hunter',
    title: 'Chasseur de points',
    emoji: '💎',
    rarity: Rarity.epic,
    description: '3 000 points cumulés.',
    rule: TotalScore(3000),
  ),
];

/// Un rang du joueur, obtenu avec ses points d'expérience (la somme de tous ses scores).
class Rank {
  final int minXp;
  final String title;
  final String emoji;
  const Rank(this.minXp, this.title, this.emoji);
}

const kRanks = <Rank>[
  Rank(0, 'Apprenti déco', '🌱'),
  Rank(500, 'Décorateur', '🛋️'),
  Rank(1500, 'Designer', '🎨'),
  Rank(3500, 'Architecte d’intérieur', '📐'),
  Rank(7000, 'Maître Decora', '👑'),
];

class RewardsEngine {
  RewardsEngine._();

  static List<Reward> get trophies => kRewards.where((r) => r.isTrophy).toList();
  static List<Reward> get badges => kRewards.where((r) => !r.isTrophy).toList();

  static Set<String> unlockedIds(GameProgress p) => {
    for (final r in kRewards)
      if (r.rule.isMet(p)) r.id,
  };

  /// Récompenses gagnées grâce à la dernière partie.
  static List<Reward> newlyUnlocked(GameProgress before, GameProgress after) {
    final already = unlockedIds(before);
    return kRewards.where((r) => !already.contains(r.id) && r.rule.isMet(after)).toList();
  }

  static Rank rankFor(int xp) => kRanks.lastWhere((r) => xp >= r.minXp);

  static Rank? nextRank(int xp) {
    final i = kRanks.indexOf(rankFor(xp));
    return i + 1 < kRanks.length ? kRanks[i + 1] : null;
  }

  /// Avancement vers le rang suivant (1 si le rang maximal est atteint).
  static double rankProgress(int xp) {
    final current = rankFor(xp);
    final next = nextRank(xp);
    if (next == null) return 1;
    return ((xp - current.minXp) / (next.minXp - current.minXp)).clamp(0, 1).toDouble();
  }

  /// Nouveau rang si la partie en a fait changer, sinon null.
  static Rank? rankUp(GameProgress before, GameProgress after) {
    final a = rankFor(before.totalScore), b = rankFor(after.totalScore);
    return a == b ? null : b;
  }
}
