import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../game/puzzle_models.dart';
import '../../game/room_puzzle_game.dart';
import '../../viewmodels/game_viewmodel.dart';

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
    final score = PuzzleScoring.score(level: level, seconds: seconds, mistakes: mistakes);
    final stars = PuzzleScoring.stars(level: level, seconds: seconds, mistakes: mistakes);
    final vm = context.read<GameViewModel>();
    final saved = vm.submitScore(level: level, score: score, stars: stars, seconds: seconds).then((o) => o.saved);

    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    final next = level.number < kPuzzleLevels.length ? kPuzzleLevels[level.number] : null;
    final action = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ResultDialog(
        level: level,
        score: score,
        stars: stars,
        seconds: seconds,
        mistakes: mistakes,
        saved: saved,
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
          IconButton(
            tooltip: 'Recommencer',
            icon: const Icon(Icons.refresh),
            onPressed: () => _restart(_level),
          ),
        ],
      ),
      body: Column(
        children: [
          _Hud(game: _game, total: _level.pieces.length),
          Expanded(child: GameWidget(key: ValueKey('${_level.number}-${_game.hashCode}'), game: _game)),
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

class _ResultDialog extends StatelessWidget {
  final PuzzleLevel level;
  final int score;
  final int stars;
  final int seconds;
  final int mistakes;
  final Future<bool> saved;
  final bool hasNext;

  const _ResultDialog({
    required this.level,
    required this.score,
    required this.stars,
    required this.seconds,
    required this.mistakes,
    required this.saved,
    required this.hasNext,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Pièce aménagée ! 🎉', textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              3,
              (i) => Icon(i < stars ? Icons.star_rounded : Icons.star_outline_rounded, size: 40, color: const Color(0xFFE0A526)),
            ),
          ),
          const SizedBox(height: 8),
          Text('$score points', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('$seconds s · $mistakes erreur${mistakes > 1 ? 's' : ''}', style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(height: 12),
          FutureBuilder<bool>(
            future: saved,
            builder: (_, snap) {
              if (!snap.hasData) {
                return const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
                    SizedBox(width: 8),
                    Text('Enregistrement du score…', style: TextStyle(fontSize: 12)),
                  ],
                );
              }
              return Text(
                snap.data! ? 'Score enregistré dans le classement.' : 'Score non enregistré (serveur injoignable).',
                style: TextStyle(fontSize: 12, color: snap.data! ? AppColors.success : AppColors.error),
                textAlign: TextAlign.center,
              );
            },
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, 'menu'), child: const Text('Menu')),
        TextButton(onPressed: () => Navigator.pop(context, 'retry'), child: const Text('Rejouer')),
        if (hasNext)
          FilledButton(onPressed: () => Navigator.pop(context, 'next'), child: const Text('Niveau suivant')),
      ],
    );
  }
}
