import 'package:decora/game/room_challenges.dart';
import 'package:decora/models/catalog_item.dart';
import 'package:decora/models/score_models.dart';
import 'package:decora/repositories/interfaces/catalog_repository.dart';
import 'package:decora/repositories/interfaces/score_repository.dart';
import 'package:decora/viewmodels/game_viewmodel.dart';
import 'package:decora/views/game/challenge_screen.dart';
import 'package:decora/views/game/game_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

class _Scores implements ScoreRepository {
  final List<({int level, int score, int stars})> sent = [];
  final GameProgress progress;
  _Scores({this.progress = const GameProgress()});

  @override
  Future<void> submit({required int level, required int score, required int stars, required int durationS}) async =>
      sent.add((level: level, score: score, stars: stars));
  @override
  Future<GameProgress> myProgress() async => progress;
  @override
  Future<List<LeaderboardEntry>> leaderboard({int? level}) async => const [];
}

class _Catalog implements CatalogRepository {
  @override
  Future<List<CatalogCategory>> categories() async => const [];
  @override
  Future<List<CatalogItem>> items({int? categoryId, String? query}) async => const [];
}

void main() {
  setUp(() async => initializeDateFormatting('fr_FR'));

  Future<GameViewModel> openGame(WidgetTester tester, _Scores scores) async {
    tester.view.physicalSize = const Size(900, 7000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final vm = GameViewModel(scores, _Catalog());
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: vm,
        child: const MaterialApp(home: GameScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    return vm;
  }

  testWidgets('les niveaux 3D sont verrouillés tant que le niveau 1 n\'est pas réussi', (tester) async {
    await openGame(tester, _Scores());
    expect(find.text('Aménagement 3D'), findsOneWidget);
    expect(find.text('Le studio étudiant'), findsOneWidget);
    expect(
      find.textContaining('Termine le niveau 1 pour le débloquer'),
      findsNWidgets(2),
      reason: 'niveau 2 (2D) et niveau 6 (3D)',
    );
  });

  testWidgets('une fois le niveau 1 réussi, le niveau 3D s\'ouvre avec sa pièce, ses règles et son chrono', (
    tester,
  ) async {
    await openGame(
      tester,
      _Scores(
        progress: const GameProgress(bestScore: {1: 640}, bestStars: {1: 2}, totalScore: 640, games: 1),
      ),
    );
    await tester.tap(find.text('Le studio étudiant'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Niveau 6'), findsOneWidget);
    expect(find.text('Porte dégagée'), findsOneWidget);
    expect(find.text('Fenêtre dégagée'), findsOneWidget);
    expect(find.text('0:00'), findsOneWidget);
  });

  testWidgets('terminer sans avoir tout placé est refusé', (tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final vm = GameViewModel(_Scores(), _Catalog());
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: vm,
        child: MaterialApp(home: ChallengeScreen(challenge: kRoomChallenges.first)),
      ),
    );
    await tester.pump();
    await tester.tap(find.textContaining('Terminer'));
    await tester.pump();
    expect(find.textContaining('Place d\'abord tous les meubles'), findsOneWidget);
  });

  testWidgets('une pièce bien aménagée est notée, enregistrée et récompensée', (tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final scores = _Scores();
    final vm = GameViewModel(scores, _Catalog());
    final challenge = kRoomChallenges.first;
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: vm,
        child: MaterialApp(home: ChallengeScreen(challenge: challenge)),
      ),
    );
    await tester.pump();

    // Le joueur place chaque meuble en touchant le plateau.
    for (final item in challenge.items) {
      await tester.tap(find.text(item.name).first);
      await tester.pump();
    }
    expect(
      find.textContaining('5/5 placés').evaluate().isEmpty,
      isTrue,
      reason: 'le bouton affiche maintenant les règles',
    );
    await tester.tap(find.textContaining('Terminer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(tester.takeException(), isNull);
    expect(find.textContaining('points'), findsWidgets);
    expect(find.text('Meubles placés'), findsOneWidget);
    expect(find.text('Règles de décoration'), findsOneWidget);
    expect(scores.sent, hasLength(1));
    expect(scores.sent.single.level, 6);
    expect(scores.sent.single.score, greaterThanOrEqualTo(5 * ChallengeScoring.pointsPerItem));
    await tester.pump(const Duration(seconds: 4));
  });
}
