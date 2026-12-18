import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/routing/transitions.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_drawer.dart';
import '../../core/widgets/common_widgets.dart';
import '../../game/puzzle_models.dart';
import '../../game/rewards.dart';
import '../../models/score_models.dart';
import '../../viewmodels/game_viewmodel.dart';
import '../../game/room_challenges.dart';
import 'challenge_screen.dart';
import 'puzzle_screen.dart';
import 'reward_widgets.dart';
import 'trophy_screen.dart';

final _points = NumberFormat.decimalPattern('fr_FR');

/// Onglet Jeu : choix du niveau et classement.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  @override
  void initState() {
    super.initState();
    final vm = context.read<GameViewModel>();
    WidgetsBinding.instance.addPostFrameCallback((_) => vm.load());
  }

  void _openReward(BuildContext context, GameViewModel vm, Reward reward) {
    if (vm.unlockedIds.contains(reward.id)) {
      Navigator.push(context, sharedAxisRoute(TrophyScreen(reward: reward, item: vm.itemFor(reward))));
    } else {
      showRewardHint(context, reward, vm.progress);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Room Puzzle'), leading: const AppMenuButton(), leadingWidth: 64),
      body: RefreshIndicator(
        onRefresh: vm.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _RankCard(vm: vm).animate().fadeIn(duration: 350.ms).slideY(begin: 0.08),
            const SizedBox(height: 18),
            const _SectionTitle(icon: Icons.extension_rounded, title: 'Niveaux', color: AppColors.primary),
            Text(
              'Glisse chaque meuble à sa place, vite et sans erreur : les étoiles débloquent des trophées.',
              style: TextStyle(color: Colors.grey.shade700, height: 1.4, fontSize: 13),
            ),
            const SizedBox(height: 10),
            ...kPuzzleLevels.indexed.map(
              (e) => _LevelCard(
                number: e.$2.number,
                title: e.$2.title,
                subtitle: e.$2.subtitle,
                unlocked: vm.isUnlocked(e.$2),
                lockedText: 'Termine le niveau ${e.$2.number - 1} pour le débloquer',
                onPlay: () => Navigator.push(
                  context,
                  sharedAxisRoute(
                    ChangeNotifierProvider.value(
                      value: vm,
                      child: PuzzleScreen(level: e.$2),
                    ),
                  ),
                ),
              ).animate().fadeIn(delay: (80 * e.$1).ms).slideY(begin: 0.1),
            ),
            const SizedBox(height: 14),
            const _SectionTitle(icon: Icons.view_in_ar_rounded, title: 'Aménagement 3D', color: AppColors.secondary),
            Text(
              'Des pièces de toutes tailles, avec portes et fenêtres : place chaque meuble en 3D comme dans la réalité et respecte les règles de décoration.',
              style: TextStyle(color: Colors.grey.shade700, height: 1.4, fontSize: 13),
            ),
            const SizedBox(height: 10),
            ...kRoomChallenges.map(
              (c) => _LevelCard(
                number: c.number,
                title: c.title,
                subtitle: c.subtitle,
                icon: Icons.view_in_ar_rounded,
                unlocked: vm.isChallengeUnlocked(c),
                lockedText:
                    'Termine le niveau ${c.number == kRoomChallenges.first.number ? 1 : c.number - 1} pour le débloquer',
                onPlay: () => Navigator.push(
                  context,
                  sharedAxisRoute(
                    ChangeNotifierProvider.value(
                      value: vm,
                      child: ChallengeScreen(challenge: c),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _SectionTitle(
              icon: Icons.view_in_ar_rounded,
              title: 'Collection 3D',
              color: AppColors.violet,
              trailing: '${vm.trophiesUnlocked} / ${RewardsEngine.trophies.length}',
            ),
            Text(
              'Chaque trophée est un vrai meuble en 3D que tu peux faire tourner.',
              style: TextStyle(color: Colors.grey.shade700, height: 1.4, fontSize: 13),
            ),
            const SizedBox(height: 10),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.78,
              children: [
                for (final r in RewardsEngine.trophies)
                  TrophyCard(
                    reward: r,
                    item: vm.itemFor(r),
                    unlocked: vm.unlockedIds.contains(r.id),
                    progress: vm.progress,
                    onTap: () => _openReward(context, vm, r),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            _SectionTitle(
              icon: Icons.military_tech_rounded,
              title: 'Badges',
              color: AppColors.secondary,
              trailing:
                  '${RewardsEngine.badges.where((b) => vm.unlockedIds.contains(b.id)).length} / ${RewardsEngine.badges.length}',
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 128,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final b in RewardsEngine.badges)
                    Padding(
                      padding: const EdgeInsets.only(right: 12, bottom: 6),
                      child: BadgeTile(
                        reward: b,
                        unlocked: vm.unlockedIds.contains(b.id),
                        onTap: () => vm.unlockedIds.contains(b.id)
                            ? showAppSnack(context, '${b.emoji} ${b.title} : ${b.description}')
                            : showRewardHint(context, b, vm.progress),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const _SectionTitle(icon: Icons.emoji_events_rounded, title: 'Classement', color: Color(0xFFE59A00)),
            const SizedBox(height: 8),
            if (!vm.loaded && vm.isLoading)
              const ShimmerBox(height: 160, radius: 16)
            else if (!vm.loaded && vm.errorMessage != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.cloud_off_outlined),
                  title: const Text('Classement indisponible'),
                  subtitle: Text(vm.errorMessage!),
                  trailing: IconButton(icon: const Icon(Icons.refresh), onPressed: vm.load),
                ),
              )
            else if (vm.leaderboard.isEmpty)
              const Card(child: ListTile(title: Text('Aucun score pour l\'instant. Sois le premier !')))
            else
              ...vm.leaderboard.indexed.map((e) => _Row(rank: e.$1 + 1, entry: e.$2)),
          ],
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final int number;
  final String title;
  final String subtitle;
  final bool unlocked;
  final String lockedText;
  final VoidCallback onPlay;
  final IconData? icon;

  const _LevelCard({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.unlocked,
    required this.lockedText,
    required this.onPlay,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameViewModel>();
    final best = vm.progress.bestScore[number];
    final stars = vm.progress.bestStars[number] ?? 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: AppColors.night.withValues(alpha: 0.07), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: unlocked ? onPlay : () => showAppSnack(context, lockedText),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: unlocked ? AppGradients.hero : null,
                    color: unlocked ? null : Colors.black12,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: unlocked
                      ? (icon != null
                            ? Icon(icon, color: Colors.white, size: 24)
                            : Text(
                                '$number',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
                              ))
                      : const Icon(Icons.lock_rounded, color: Colors.black38, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                      const SizedBox(height: 2),
                      Text(
                        unlocked
                            ? '$subtitle${best != null ? ' · record ${_points.format(best)} pts' : ''}'
                            : lockedText,
                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                if (unlocked)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 1; i <= 3; i++)
                            Icon(
                              i <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
                              size: 20,
                              color: i <= stars ? AppColors.accent : Colors.black26,
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      const Icon(Icons.play_circle_fill_rounded, color: AppColors.primary, size: 30),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final String? trailing;

  const _SectionTitle({required this.icon, required this.title, required this.color, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 10),
          Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const Spacer(),
          if (trailing != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
              child: Text(
                trailing!,
                style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12.5),
              ),
            ),
        ],
      ),
    );
  }
}

/// En-tête : rang du joueur, points d'expérience et statistiques.
class _RankCard extends StatelessWidget {
  final GameViewModel vm;
  const _RankCard({required this.vm});

  @override
  Widget build(BuildContext context) {
    final rank = vm.rank;
    final next = vm.nextRank;
    final xp = vm.progress.totalScore;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppGradients.deep,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(color: AppColors.violet.withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), shape: BoxShape.circle),
                child: Text(rank.emoji, style: const TextStyle(fontSize: 30)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TON RANG',
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 11,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      rank.title,
                      style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _points.format(xp),
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const Text('points', style: TextStyle(color: Colors.white60, fontSize: 11.5)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: vm.rankProgress,
              minHeight: 9,
              color: AppColors.accent,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            next == null
                ? 'Rang maximal atteint, bravo !'
                : 'Encore ${_points.format(next.minXp - xp)} points pour devenir « ${next.title} » ${next.emoji}',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _Stat(
                icon: Icons.star_rounded,
                color: AppColors.accent,
                text: '${vm.progress.totalStars} / ${(kPuzzleLevels.length + kRoomChallenges.length) * 3}',
                label: 'étoiles',
              ),
              _Stat(
                icon: Icons.view_in_ar_rounded,
                color: const Color(0xFFB07CFF),
                text: '${vm.trophiesUnlocked} / ${RewardsEngine.trophies.length}',
                label: 'trophées',
              ),
              _Stat(
                icon: Icons.sports_esports_rounded,
                color: const Color(0xFF5BE3A8),
                text: '${vm.progress.games}',
                label: 'parties',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  final String label;
  const _Stat({required this.icon, required this.color, required this.text, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              text,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
            ),
            Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10.5)),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final int rank;
  final LeaderboardEntry entry;
  const _Row({required this.rank, required this.entry});

  @override
  Widget build(BuildContext context) {
    const medals = ['🥇', '🥈', '🥉'];
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        dense: true,
        leading: SizedBox(
          width: 56,
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: rank <= 3
                    ? Text(medals[rank - 1], style: const TextStyle(fontSize: 20))
                    : Text('$rank', style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              UserAvatar(initials: entry.name[0].toUpperCase(), photoUrl: entry.photoUrl, radius: 14),
            ],
          ),
        ),
        title: Text(entry.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${entry.games} partie${entry.games > 1 ? 's' : ''}'),
        trailing: Text(
          '${_points.format(entry.bestScore)} pts',
          style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary),
        ),
      ),
    );
  }
}
