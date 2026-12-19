import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../game/room_challenges.dart';
import '../../planner/planner_controller.dart';
import '../../viewmodels/game_viewmodel.dart';
import '../planner/planner_view.dart';
import 'puzzle_screen.dart';

/// Une partie en 3D : le joueur aménage la pièce comme dans la réalité, les règles se valident en direct.
class ChallengeScreen extends StatefulWidget {
  final RoomChallenge challenge;
  const ChallengeScreen({super.key, required this.challenge});

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen> {
  late RoomChallenge _challenge = widget.challenge;
  late PlannerController _controller = _newController();
  final _stopwatch = Stopwatch()..start();
  Timer? _ticker;
  int _seconds = 0;
  bool _finishing = false;

  PlannerController _newController() =>
      PlannerController(room: _challenge.room, items: _challenge.items, openings: _challenge.openings);

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_finishing) setState(() => _seconds = _stopwatch.elapsed.inSeconds);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _restart(RoomChallenge challenge) {
    final old = _controller;
    setState(() {
      _challenge = challenge;
      _controller = _newController();
      _stopwatch
        ..reset()
        ..start();
      _seconds = 0;
      _finishing = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  Future<void> _finish() async {
    final report = _challenge.evaluate(_controller.items);
    if (!report.allPlaced) {
      showAppSnack(context, 'Place d\'abord tous les meubles dans la pièce.', error: true);
      return;
    }
    _stopwatch.stop();
    setState(() => _finishing = true);
    final seconds = _stopwatch.elapsed.inSeconds;
    final score = ChallengeScoring.score(_challenge, report, seconds);
    final stars = ChallengeScoring.stars(_challenge, report, seconds);
    final vm = context.read<GameViewModel>();
    final outcome = vm.submitResult(levelNumber: _challenge.number, score: score, stars: stars, seconds: seconds);
    final index = kRoomChallenges.indexWhere((c) => c.number == _challenge.number);
    final next = index >= 0 && index + 1 < kRoomChallenges.length ? kRoomChallenges[index + 1] : null;

    final action = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ResultDialog(
        title: report.perfect ? 'Aménagement parfait ! 🎉' : 'Pièce aménagée',
        total: score,
        stars: stars,
        subtitle: '$seconds s · ${report.passed} / ${report.results.length} règles respectées',
        lines: [
          ResultLine('Meubles placés', ChallengeScoring.itemsPoints(report)),
          ResultLine('Règles de décoration', ChallengeScoring.rulesPoints(report)),
          ResultLine('Rapidité', ChallengeScoring.timeBonus(_challenge, seconds)),
          if (report.perfect) ResultLine('Aménagement parfait', ChallengeScoring.perfectBonus, highlight: true),
        ],
        extra: _RulesSummary(report: report),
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
        _restart(_challenge);
      default:
        Navigator.of(context).pop();
    }
  }

  String _clock() => '${_seconds ~/ 60}:${(_seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Niveau ${_challenge.number} · ${_challenge.title}'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Chip(
                avatar: const Icon(Icons.timer_outlined, size: 16),
                label: Text(_clock(), style: const TextStyle(fontWeight: FontWeight.w800)),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
          IconButton(tooltip: 'Recommencer', icon: const Icon(Icons.refresh), onPressed: () => _restart(_challenge)),
        ],
      ),
      body: PlannerView(
        key: ValueKey('${_challenge.number}-${_controller.hashCode}'),
        controller: _controller,
        showClearance: true,
        hint:
            'Ta pièce fait ${_challenge.sizeLabel} · glisse pour tourner, la zone verte devant la porte doit rester libre',
        extraActions: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            final report = _challenge.evaluate(_controller.items);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final r in report.results)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        avatar: Icon(
                          r.ok ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                          size: 16,
                          color: r.ok ? AppColors.success : AppColors.muted,
                        ),
                        label: Text(r.rule.label, style: const TextStyle(fontSize: 11.5)),
                        backgroundColor: r.ok ? AppColors.success.withValues(alpha: 0.12) : null,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _finish,
                    icon: const Icon(Icons.flag_rounded),
                    label: Text(
                      report.allPlaced
                          ? 'Terminer · ${report.passed}/${report.results.length} règles'
                          : 'Terminer (${report.placed}/${report.total} placés)',
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Les règles réussies et ratées, pour que le joueur sache quoi améliorer.
class _RulesSummary extends StatelessWidget {
  final HarmonyReport report;
  const _RulesSummary({required this.report});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        children: [
          for (final r in report.results)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 1.5),
              child: Row(
                children: [
                  Icon(
                    r.ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    size: 16,
                    color: r.ok ? AppColors.success : AppColors.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(r.rule.label, style: const TextStyle(fontSize: 12.5))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
