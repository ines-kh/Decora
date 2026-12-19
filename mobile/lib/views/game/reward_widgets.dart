import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../game/rewards.dart';
import '../../models/catalog_item.dart';
import '../../models/score_models.dart';

/// Couleurs associées à chaque rareté.
extension RarityStyle on Rarity {
  Color get color => switch (this) {
    Rarity.common => const Color(0xFF6B7C93),
    Rarity.rare => AppColors.secondary,
    Rarity.epic => AppColors.violet,
    Rarity.legendary => const Color(0xFFE59A00),
  };

  List<Color> get gradient => switch (this) {
    Rarity.common => const [Color(0xFF6B7C93), Color(0xFF9FB0C6)],
    Rarity.rare => const [AppColors.secondary, Color(0xFFE39A54)],
    Rarity.epic => const [AppColors.violet, Color(0xFFD98B55)],
    Rarity.legendary => const [Color(0xFFE59A00), Color(0xFFFFD54F)],
  };
}

/// Pastille de rareté (Commun, Rare, Épique, Légendaire).
class RarityChip extends StatelessWidget {
  final Rarity rarity;
  const RarityChip(this.rarity, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: rarity.gradient),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        rarity.label,
        style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.3),
      ),
    );
  }
}

/// Carte d'un trophée 3D : photo du meuble gagné, ou silhouette verrouillée avec l'objectif.
class TrophyCard extends StatelessWidget {
  final Reward reward;
  final CatalogItem? item;
  final bool unlocked;
  final GameProgress progress;
  final VoidCallback onTap;

  const TrophyCard({
    super.key,
    required this.reward,
    required this.item,
    required this.unlocked,
    required this.progress,
    required this.onTap,
  });

  static const _grayscale = ColorFilter.matrix(<double>[
    0.33, 0.33, 0.33, 0, 0, //
    0.33, 0.33, 0.33, 0, 0,
    0.33, 0.33, 0.33, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final color = reward.rarity.color;
    final image = item?.imageUrl;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: unlocked ? color : AppColors.hairline, width: unlocked ? 2 : 1),
        boxShadow: [
          BoxShadow(
            color: unlocked
                ? color.withValues(alpha: reward.rarity == Rarity.legendary ? 0.5 : 0.28)
                : AppColors.hairline,
            blurRadius: unlocked ? 16 : 6,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (image != null)
                      ColorFiltered(
                        colorFilter: unlocked ? const ColorFilter.mode(Colors.transparent, BlendMode.dst) : _grayscale,
                        child: NetImage(image, fallbackIcon: Icons.chair_outlined),
                      )
                    else
                      Container(
                        color: color.withValues(alpha: 0.12),
                        alignment: Alignment.center,
                        child: Text(reward.emoji, style: const TextStyle(fontSize: 46)),
                      ),
                    if (!unlocked) Container(color: AppColors.brown.withValues(alpha: 0.62)),
                    Positioned(top: 8, left: 8, child: RarityChip(reward.rarity)),
                    if (unlocked)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.view_in_ar, size: 13, color: Colors.white),
                              SizedBox(width: 3),
                              Text(
                                '3D',
                                style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      const Center(child: Icon(Icons.lock_rounded, color: Colors.white, size: 38)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 9, 12, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      unlocked ? reward.title : '???',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                    const SizedBox(height: 3),
                    if (unlocked)
                      Text(
                        'À explorer en 3D',
                        style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w600),
                      )
                    else ...[
                      Text(
                        reward.rule.hint,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, color: AppColors.muted),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: reward.rule.progress(progress),
                          minHeight: 5,
                          color: color,
                          backgroundColor: AppColors.hairline,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Badge sans modèle 3D.
class BadgeTile extends StatelessWidget {
  final Reward reward;
  final bool unlocked;
  final VoidCallback onTap;

  const BadgeTile({super.key, required this.reward, required this.unlocked, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = reward.rarity.color;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 112,
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
        decoration: BoxDecoration(
          color: unlocked ? AppColors.surface : AppColors.hairline,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: unlocked ? color : AppColors.hairline, width: unlocked ? 1.8 : 1),
          boxShadow: unlocked
              ? [BoxShadow(color: color.withValues(alpha: 0.25), blurRadius: 10, offset: const Offset(0, 4))]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: unlocked ? LinearGradient(colors: reward.rarity.gradient) : null,
                color: unlocked ? null : AppColors.hairline,
                shape: BoxShape.circle,
              ),
              child: unlocked
                  ? Text(reward.emoji, style: const TextStyle(fontSize: 24))
                  : Icon(Icons.lock_rounded, color: AppColors.muted, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              unlocked ? reward.title : '???',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: unlocked ? AppColors.night : AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Feuille qui explique comment obtenir une récompense verrouillée.
Future<void> showRewardHint(BuildContext context, Reward reward, GameProgress progress) {
  final color = reward.rarity.color;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_rounded, size: 40, color: color),
            const SizedBox(height: 10),
            RarityChip(reward.rarity),
            const SizedBox(height: 10),
            Text(
              reward.isTrophy ? 'Trophée 3D verrouillé' : 'Badge verrouillé',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(reward.rule.hint, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: reward.rule.progress(progress),
                minHeight: 9,
                color: color,
                backgroundColor: AppColors.hairline,
              ),
            ),
            const SizedBox(height: 6),
            Text(reward.rule.progressText(progress), style: TextStyle(color: AppColors.muted)),
          ],
        ),
      ),
    ),
  );
}
