/// Un meuble à placer dans la pièce.
/// Les positions et tailles sont en proportion de la pièce (0 à 1),
/// pour que le jeu s'adapte à toutes les tailles d'écran.
class PuzzlePieceSpec {
  final String id;
  final String label;
  final String emoji;
  final double x; // centre de l'emplacement correct
  final double y;
  final double w;
  final double h;

  const PuzzlePieceSpec({
    required this.id,
    required this.label,
    required this.emoji,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
  });
}

class PuzzleLevel {
  final int number;
  final String title;
  final String subtitle;
  final List<PuzzlePieceSpec> pieces;

  const PuzzleLevel({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.pieces,
  });

  /// Temps de référence : en dessous, le joueur gagne un bonus.
  int get parSeconds => 20 + pieces.length * 10;
}

const kPuzzleLevels = <PuzzleLevel>[
  PuzzleLevel(
    number: 1,
    title: 'La chambre',
    subtitle: '3 meubles',
    pieces: [
      PuzzlePieceSpec(id: 'bed', label: 'Lit', emoji: '🛏️', x: 0.32, y: 0.40, w: 0.46, h: 0.52),
      PuzzlePieceSpec(id: 'night', label: 'Chevet', emoji: '🕯️', x: 0.67, y: 0.17, w: 0.17, h: 0.20),
      PuzzlePieceSpec(id: 'wardrobe', label: 'Armoire', emoji: '🚪', x: 0.82, y: 0.62, w: 0.22, h: 0.50),
    ],
  ),
  PuzzleLevel(
    number: 2,
    title: 'Le salon',
    subtitle: '4 meubles',
    pieces: [
      PuzzlePieceSpec(id: 'sofa', label: 'Canapé', emoji: '🛋️', x: 0.38, y: 0.78, w: 0.54, h: 0.22),
      PuzzlePieceSpec(id: 'table', label: 'Table basse', emoji: '☕', x: 0.38, y: 0.48, w: 0.28, h: 0.18),
      PuzzlePieceSpec(id: 'tv', label: 'Télé', emoji: '📺', x: 0.38, y: 0.10, w: 0.40, h: 0.12),
      PuzzlePieceSpec(id: 'lamp', label: 'Lampe', emoji: '💡', x: 0.85, y: 0.80, w: 0.12, h: 0.16),
    ],
  ),
  PuzzleLevel(
    number: 3,
    title: 'Le bureau',
    subtitle: '6 meubles',
    pieces: [
      PuzzlePieceSpec(id: 'desk', label: 'Bureau', emoji: '💻', x: 0.36, y: 0.20, w: 0.52, h: 0.20),
      PuzzlePieceSpec(id: 'chair', label: 'Chaise', emoji: '🪑', x: 0.36, y: 0.46, w: 0.16, h: 0.18),
      PuzzlePieceSpec(id: 'shelf', label: 'Étagère', emoji: '📚', x: 0.88, y: 0.35, w: 0.14, h: 0.55),
      PuzzlePieceSpec(id: 'plant', label: 'Plante', emoji: '🪴', x: 0.10, y: 0.82, w: 0.13, h: 0.16),
      PuzzlePieceSpec(id: 'rug', label: 'Tapis', emoji: '🟫', x: 0.45, y: 0.78, w: 0.40, h: 0.26),
      PuzzlePieceSpec(id: 'lamp', label: 'Lampe', emoji: '💡', x: 0.70, y: 0.12, w: 0.11, h: 0.15),
    ],
  ),
  PuzzleLevel(
    number: 4,
    title: 'La cuisine',
    subtitle: '6 meubles',
    pieces: [
      PuzzlePieceSpec(id: 'fridge', label: 'Réfrigérateur', emoji: '🧊', x: 0.10, y: 0.20, w: 0.16, h: 0.34),
      PuzzlePieceSpec(id: 'stove', label: 'Cuisinière', emoji: '🍳', x: 0.30, y: 0.12, w: 0.18, h: 0.20),
      PuzzlePieceSpec(id: 'sink', label: 'Évier', emoji: '🚰', x: 0.58, y: 0.12, w: 0.22, h: 0.20),
      PuzzlePieceSpec(id: 'table', label: 'Table', emoji: '🍽️', x: 0.50, y: 0.58, w: 0.40, h: 0.30),
      PuzzlePieceSpec(id: 'chair', label: 'Chaise', emoji: '🪑', x: 0.12, y: 0.62, w: 0.14, h: 0.18),
      PuzzlePieceSpec(id: 'lamp', label: 'Lampe', emoji: '💡', x: 0.88, y: 0.20, w: 0.12, h: 0.16),
    ],
  ),
  PuzzleLevel(
    number: 5,
    title: 'La salle de bain',
    subtitle: '6 meubles',
    pieces: [
      PuzzlePieceSpec(id: 'bath', label: 'Baignoire', emoji: '🛁', x: 0.30, y: 0.25, w: 0.52, h: 0.30),
      PuzzlePieceSpec(id: 'toilet', label: 'Toilettes', emoji: '🚽', x: 0.80, y: 0.20, w: 0.16, h: 0.22),
      PuzzlePieceSpec(id: 'sink', label: 'Lavabo', emoji: '🚰', x: 0.80, y: 0.55, w: 0.18, h: 0.18),
      PuzzlePieceSpec(id: 'mirror', label: 'Miroir', emoji: '🪞', x: 0.30, y: 0.68, w: 0.34, h: 0.12),
      PuzzlePieceSpec(id: 'plant', label: 'Plante', emoji: '🪴', x: 0.10, y: 0.88, w: 0.12, h: 0.14),
      PuzzlePieceSpec(id: 'towels', label: 'Serviettes', emoji: '🧺', x: 0.62, y: 0.86, w: 0.20, h: 0.14),
    ],
  ),
];

/// Calcul du score, séparé du jeu pour pouvoir être testé.
class PuzzleScoring {
  static const pointsPerPiece = 100;
  static const bonusPerSecond = 10;
  static const penaltyPerMistake = 20;

  /// Prime pour un niveau terminé sans aucune erreur.
  static const perfectBonus = 200;

  /// Détail du score : utile pour l'afficher à la fin de la partie.
  static ScoreBreakdown breakdown({
    required PuzzleLevel level,
    required int seconds,
    required int mistakes,
  }) {
    final base = level.pieces.length * pointsPerPiece;
    final timeBonus = (level.parSeconds - seconds).clamp(0, level.parSeconds) * bonusPerSecond;
    final perfect = mistakes == 0 ? perfectBonus : 0;
    final penalty = mistakes * penaltyPerMistake;
    return ScoreBreakdown(base: base, timeBonus: timeBonus, perfect: perfect, penalty: penalty);
  }

  static int score({
    required PuzzleLevel level,
    required int seconds,
    required int mistakes,
  }) => breakdown(level: level, seconds: seconds, mistakes: mistakes).total;

  /// Étoiles de 1 à 3 selon la rapidité et les erreurs.
  static int stars({required PuzzleLevel level, required int seconds, required int mistakes}) {
    if (mistakes == 0 && seconds <= level.parSeconds ~/ 2) return 3;
    if (mistakes <= 2 && seconds <= level.parSeconds) return 2;
    return 1;
  }

  /// Un meuble est bien placé si son centre est assez proche de son emplacement.
  static bool isSnapped(double distance, double tolerance) => distance <= tolerance;
}

/// Les différents éléments qui composent un score.
class ScoreBreakdown {
  final int base;
  final int timeBonus;
  final int perfect;
  final int penalty;

  const ScoreBreakdown({required this.base, required this.timeBonus, required this.perfect, required this.penalty});

  int get total => (base + timeBonus + perfect - penalty).clamp(0, 100000);
}
