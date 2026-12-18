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
  tester.view.physicalSize = const Size(900, 6000);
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
  testWidgets('affiche les niveaux avec leurs étoiles, le record et le classement', (tester) async {
    await _open(tester);
    expect(find.text('La chambre'), findsOneWidget);
    expect(find.textContaining('record'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsWidgets);
    expect(find.text('Ines'), findsOneWidget);
    expect(find.text('Sami'), findsOneWidget);
  });

  testWidgets('affiche le rang du joueur et sa progression', (tester) async {
    await _open(tester);
    expect(find.text('Décorateur'), findsOneWidget, reason: '640 points : rang Décorateur');
    expect(find.textContaining('Designer'), findsOneWidget, reason: 'le prochain rang est annoncé');
    expect(find.text('TON RANG'), findsOneWidget);
  });

  testWidgets('la collection 3D montre les trophées gagnés et verrouille les autres', (tester) async {
    await _open(tester);
    expect(find.text('Collection 3D'), findsOneWidget);
    expect(find.text('1 / 10'), findsWidgets, reason: 'la lanterne est gagnée (niveau 1 terminé)');
    expect(find.text('???'), findsWidgets);
    expect(find.byIcon(Icons.lock_rounded), findsWidgets);
  });

  testWidgets('toucher un trophée verrouillé explique comment l\'obtenir', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Termine le niveau 2').first);
    await tester.pumpAndSettle();
    expect(find.text('Trophée 3D verrouillé'), findsOneWidget);
    expect(find.text('Termine le niveau 2'), findsWidgets);
  });

  testWidgets('toucher un trophée gagné ouvre sa fiche', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Lanterne rétro').first);
    await tester.pumpAndSettle();
    expect(find.text('Mon trophée'), findsOneWidget);
    expect(find.text('Débloqué'), findsOneWidget);
  });

  testWidgets('les badges sont affichés', (tester) async {
    await _open(tester);
    expect(find.text('Badges'), findsOneWidget);
    expect(find.text('Premiers pas'), findsOneWidget, reason: 'une partie jouée');
  });

  testWidgets('le niveau 3 est verrouillé tant que le 2 n\'est pas réussi', (tester) async {
    await _open(tester);
    expect(find.textContaining('Termine le niveau 2 pour le débloquer'), findsOneWidget);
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
