import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/routing/transitions.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_drawer.dart';
import '../../core/widgets/common_widgets.dart';
import '../../game/puzzle_models.dart';
import '../../models/score_models.dart';
import '../../viewmodels/game_viewmodel.dart';
import 'puzzle_screen.dart';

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
            Text(
              'Glisse chaque meuble à sa place dans la pièce, le plus vite possible et sans te tromper.',
              style: TextStyle(color: Colors.grey.shade700, height: 1.4),
            ),
            const SizedBox(height: 16),
            ...kPuzzleLevels.indexed.map(
              (e) => _LevelCard(level: e.$2).animate().fadeIn(delay: (100 * e.$1).ms).slideY(begin: 0.1),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Icon(Icons.emoji_events_outlined, color: Color(0xFFE0A526)),
                const SizedBox(width: 8),
                Text(
                  'Classement',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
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
  final PuzzleLevel level;
  const _LevelCard({required this.level});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameViewModel>();
    final unlocked = vm.isUnlocked(level);
    final best = vm.progress.bestScore[level.number];
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: unlocked ? AppColors.primary : Colors.grey.shade300,
          foregroundColor: Colors.white,
          child: unlocked ? Text('${level.number}') : const Icon(Icons.lock_outline, size: 20),
        ),
        title: Text(level.title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
          unlocked
              ? '${level.subtitle}${best != null ? ' · record ${_points.format(best)} pts' : ''}'
              : 'Termine le niveau ${level.number - 1} pour le débloquer',
        ),
        trailing: Icon(unlocked ? Icons.play_circle_fill_rounded : null, color: AppColors.primary, size: 34),
        onTap: unlocked
            ? () => Navigator.push(
                context,
                sharedAxisRoute(
                  ChangeNotifierProvider.value(
                    value: vm,
                    child: PuzzleScreen(level: level),
                  ),
                ),
              )
            : () => showAppSnack(context, 'Termine d\'abord le niveau ${level.number - 1}.'),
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
