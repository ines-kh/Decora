import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../game/puzzle_models.dart';
import '../../game/rewards.dart';
import '../../game/room_puzzle_game.dart';
import '../../viewmodels/game_viewmodel.dart';
import 'reward_widgets.dart';

/// Une partie : le jeu Flame avec le chrono et les erreurs affichés au-dessus.
class PuzzleScreen extends StatefulWidget {
  final PuzzleLevel level;
  const PuzzleScreen({super.key, required this.level});

  @override
  State<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<PuzzleScreen> {
  late RoomPuzzleGame _game = _newGame();
  late PuzzleLevel _level = widget.level;

  RoomPuzzleGame _newGame() => RoomPuzzleGame(level: _level, onComplete: _onComplete);

  Future<void> _onComplete(int seconds, int mistakes) async {
    final level = _level;
    final breakdown = PuzzleScoring.breakdown(level: level, seconds: seconds, mistakes: mistakes);
    final stars = PuzzleScoring.stars(level: level, seconds: seconds, mistakes: mistakes);
    final vm = context.read<GameViewModel>();
    final outcome = vm.submitScore(level: level, score: breakdown.total, stars: stars, seconds: seconds);

    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    final next = level.number < kPuzzleLevels.length ? kPuzzleLevels[level.number] : null;
    final action = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ResultDialog(
        total: breakdown.total,
        stars: stars,
        subtitle: '$seconds s · $mistakes erreur${mistakes > 1 ? 's' : ''}',
        lines: [
          ResultLine('Meubles placés', breakdown.base),
          ResultLine('Rapidité', breakdown.timeBonus),
          if (breakdown.perfect > 0) ResultLine('Sans faute', breakdown.perfect, highlight: true),
          if (breakdown.penalty > 0) ResultLine('Erreurs', -breakdown.penalty),
        ],
        outcome: outcome,
        vm: vm,
        hasNext: next != null,
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'next':
        _restart(next!);
      case 'retry':
        _restart(level);
      default:
        Navigator.of(context).pop();
    }
  }

  void _restart(PuzzleLevel level) {
    setState(() {
      _level = level;
      _game = _newGame();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Niveau ${_level.number} · ${_level.title}'),
        actions: [
          IconButton(tooltip: 'Recommencer', icon: const Icon(Icons.refresh), onPressed: () => _restart(_level)),
        ],
      ),
      body: Column(
        children: [
          _Hud(game: _game, total: _level.pieces.length),
          Expanded(
            child: GameWidget(key: ValueKey('${_level.number}-${_game.hashCode}'), game: _game),
          ),
        ],
      ),
    );
  }
}

class _Hud extends StatelessWidget {
  final RoomPuzzleGame game;
  final int total;
  const _Hud({required this.game, required this.total});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _Stat(icon: Icons.timer_outlined, listenable: game.elapsed, format: (v) => '$v s'),
          _Stat(icon: Icons.chair_outlined, listenable: game.placed, format: (v) => '$v / $total'),
          _Stat(icon: Icons.close_rounded, listenable: game.mistakes, format: (v) => '$v erreur${v > 1 ? 's' : ''}'),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final ValueNotifier<int> listenable;
  final String Function(int) format;

  const _Stat({required this.icon, required this.listenable, required this.format});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: listenable,
      builder: (_, value, _) => Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(format(value), style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

final _points = NumberFormat.decimalPattern('fr_FR');

/// Une ligne du détail du score (valeur négative = pénalité).
class ResultLine {
  final String label;
  final int value;
  final bool highlight;
  const ResultLine(this.label, this.value, {this.highlight = false});
}

/// Fin de partie : étoiles, score, détail, récompenses débloquées et choix de la suite.
class ResultDialog extends StatelessWidget {
  final String title;
  final int stars;
  final int total;
  final String subtitle;
  final List<ResultLine> lines;
  final Widget? extra;
  final Future<ScoreOutcome> outcome;
  final GameViewModel vm;
  final bool hasNext;

  const ResultDialog({
    super.key,
    this.title = 'Pièce aménagée ! 🎉',
    required this.stars,
    required this.total,
    required this.subtitle,
    required this.lines,
    this.extra,
    required this.outcome,
    required this.vm,
    required this.hasNext,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                decoration: const BoxDecoration(gradient: AppGradients.deep),
                child: Column(
                  children: [
                    Text(
                      title,
                      style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < 3; i++)
                          Icon(
                                i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                                size: 46,
                                color: i < stars ? AppColors.accent : Colors.white38,
                              )
                              .animate(delay: (350 * i).ms)
                              .scale(begin: const Offset(0.1, 0.1), duration: 450.ms, curve: Curves.elasticOut)
                              .fadeIn(duration: 200.ms),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_points.format(total)} points',
                      style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                    ),
                    Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                child: Column(
                  children: [
                    for (final l in lines) _Line(l.label, l.value, highlight: l.highlight),
                    ?extra,
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: FutureBuilder<ScoreOutcome>(
                  future: outcome,
                  builder: (_, snap) {
                    if (!snap.hasData) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
                            SizedBox(width: 8),
                            Text('Enregistrement du score…', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                      );
                    }
                    final o = snap.data!;
                    return Column(
                      children: [
                        if (o.rankUp != null) _RankUpBanner(rank: o.rankUp!),
                        for (final r in o.newRewards) _NewReward(reward: r, vm: vm),
                        const SizedBox(height: 4),
                        Text(
                          o.saved
                              ? 'Score enregistré dans le classement.'
                              : 'Score non enregistré (serveur injoignable).',
                          style: TextStyle(fontSize: 12, color: o.saved ? AppColors.success : AppColors.error),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  children: [
                    TextButton(onPressed: () => Navigator.pop(context, 'menu'), child: const Text('Menu')),
                    TextButton(onPressed: () => Navigator.pop(context, 'retry'), child: const Text('Rejouer')),
                    if (hasNext)
                      FilledButton(
                        onPressed: () => Navigator.pop(context, 'next'),
                        child: const Text('Niveau suivant'),
                      ),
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

class _Line extends StatelessWidget {
  final String label;
  final int value;
  final bool highlight;
  const _Line(this.label, this.value, {this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final negative = value < 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        children: [
          Text(label, style: TextStyle(fontSize: 13.5, fontWeight: highlight ? FontWeight.w800 : FontWeight.w500)),
          const Spacer(),
          Text(
            '${negative ? '−' : '+'}${_points.format(value.abs())}',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13.5,
              color: negative ? AppColors.error : (highlight ? AppColors.secondary : AppColors.night),
            ),
          ),
        ],
      ),
    );
  }
}

class _RankUpBanner extends StatelessWidget {
  final Rank rank;
  const _RankUpBanner({required this.rank});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6, bottom: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(gradient: AppGradients.hero, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          Text(rank.emoji, style: const TextStyle(fontSize: 30)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'NOUVEAU RANG',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10.5,
                    letterSpacing: 1.3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  rank.title,
                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.3);
  }
}

class _NewReward extends StatelessWidget {
  final Reward reward;
  final GameViewModel vm;
  const _NewReward({required this.reward, required this.vm});

  @override
  Widget build(BuildContext context) {
    final color = reward.rarity.color;
    final image = vm.itemFor(reward)?.imageUrl;
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color, width: 1.6),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 54,
              height: 54,
              child: image != null
                  ? NetImage(image, fallbackIcon: Icons.chair_outlined)
                  : Container(
                      color: color.withValues(alpha: 0.2),
                      alignment: Alignment.center,
                      child: Text(reward.emoji, style: const TextStyle(fontSize: 28)),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      reward.isTrophy ? 'NOUVEAU TROPHÉE 3D' : 'NOUVEAU BADGE',
                      style: TextStyle(color: color, fontSize: 10.5, letterSpacing: 1.1, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(width: 6),
                    RarityChip(reward.rarity),
                  ],
                ),
                const SizedBox(height: 2),
                Text(reward.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                if (reward.isTrophy)
                  const Text(
                    'À retrouver dans ta collection 3D',
                    style: TextStyle(fontSize: 11.5, color: Colors.black54),
                  ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.3).then().shimmer(duration: 900.ms, color: Colors.white54);
  }
}
