import 'package:decora/models/catalog_item.dart';
import 'package:decora/models/score_models.dart';
import 'package:decora/repositories/interfaces/catalog_repository.dart';
import 'package:decora/repositories/interfaces/score_repository.dart';
import 'package:decora/viewmodels/game_viewmodel.dart';
import 'package:decora/views/game/game_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

class _Scores implements ScoreRepository {
  @override
  Future<void> submit({required int level, required int score, required int stars, required int durationS}) async {}
  @override
  Future<GameProgress> myProgress() async =>
      const GameProgress(bestScore: {1: 640}, bestStars: {1: 2}, totalScore: 640, games: 1);
  @override
  Future<List<LeaderboardEntry>> leaderboard({int? level}) async => const [
        LeaderboardEntry(userId: 'u1', name: 'Ines', bestScore: 1200, games: 4),
        LeaderboardEntry(userId: 'u2', name: 'Sami', bestScore: 900, games: 2),
      ];
}

class _Catalog implements CatalogRepository {
  @override
  Future<List<CatalogCategory>> categories() async => const [];
  @override
  Future<List<CatalogItem>> items({int? categoryId, String? query}) async => const [];
}

Future<void> _open(WidgetTester tester) async {
  await initializeDateFormatting('fr_FR');
  tester.view.physicalSize = const Size(900, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => GameViewModel(_Scores(), _Catalog()),
      child: const MaterialApp(home: GameScreen()),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('affiche les niveaux, le record et le classement', (tester) async {
    await _open(tester);
    expect(find.text('La chambre'), findsOneWidget);
    expect(find.textContaining('record'), findsOneWidget);
    expect(find.text('Ines'), findsOneWidget);
    expect(find.text('Sami'), findsOneWidget);
  });

  testWidgets('le niveau 3 est verrouillé tant que le 2 n\'est pas réussi', (tester) async {
    await _open(tester);
    expect(find.textContaining('Termine le niveau 2'), findsOneWidget);
  });

  testWidgets('ouvrir un niveau lance la partie sans erreur', (tester) async {
    await _open(tester);
    await tester.tap(find.text('La chambre'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Niveau 1'), findsOneWidget);
    expect(find.textContaining('0 / 3'), findsOneWidget);
  });
}
