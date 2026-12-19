import 'package:cross_file/cross_file.dart';
import 'package:decora/core/widgets/app_drawer.dart';
import 'package:decora/models/app_user.dart';
import 'package:decora/models/catalog_item.dart';
import 'package:decora/models/room.dart';
import 'package:decora/models/score_models.dart';
import 'package:decora/repositories/interfaces/auth_repository.dart';
import 'package:decora/repositories/interfaces/catalog_repository.dart';
import 'package:decora/repositories/interfaces/profile_repository.dart';
import 'package:decora/repositories/interfaces/room_repository.dart';
import 'package:decora/repositories/interfaces/score_repository.dart';
import 'package:decora/services/cloudinary_service.dart';
import 'package:decora/viewmodels/game_viewmodel.dart';
import 'package:decora/viewmodels/profile_viewmodel.dart';
import 'package:decora/viewmodels/rooms_viewmodel.dart';
import 'package:decora/views/profile/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

const _user = AppUser(uid: 'u1', email: 'ines@exemple.test', displayName: 'Ines Khalifa', emailVerified: true);

Room _room(String id, String name, RoomType type, double budget) => Room(
  id: id,
  name: name,
  type: type,
  widthCm: 400,
  lengthCm: 500,
  budget: budget,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

class _Auth implements AuthRepository {
  @override
  AppUser? get currentUser => _user;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Rooms implements RoomRepository {
  @override
  Stream<List<Room>> watchRooms(String uid) =>
      Stream.value([_room('1', 'Salon', RoomType.salon, 3000), _room('2', 'Chambre', RoomType.chambre, 1000)]);
  @override
  Stream<Room?> watchRoom(String uid, String roomId) => const Stream.empty();
  @override
  Future<String> addRoom(String uid, Room room) async => '';
  @override
  Future<void> updateRoom(String uid, Room room) async {}
  @override
  Future<void> deleteRoom(String uid, String roomId) async {}
}

class _Profile implements ProfileRepository {
  @override
  Stream<AppUser?> watchProfile(String uid) => const Stream.empty();
  @override
  Future<void> updateDisplayName(String uid, String name) async {}
  @override
  Future<String> updatePhoto(String uid, XFile image) async => '';
}

class _Scores implements ScoreRepository {
  @override
  Future<void> submit({required int level, required int score, required int stars, required int durationS}) async {}
  @override
  Future<GameProgress> myProgress() async =>
      const GameProgress(bestScore: {1: 700, 2: 900}, bestStars: {1: 2, 2: 3}, totalScore: 1700, games: 4);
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
  testWidgets('le profil montre l\'identité, les statistiques, le rang et la répartition du budget', (tester) async {
    await initializeDateFormatting('fr_FR');
    tester.view.physicalSize = const Size(900, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var selected = -1;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProfileViewModel(_Profile(), _Auth())),
          ChangeNotifierProvider(create: (_) => RoomsViewModel(_Rooms(), _Auth(), CloudinaryService())),
          ChangeNotifierProvider(create: (_) => GameViewModel(_Scores(), _Catalog())),
        ],
        child: MaterialApp(
          home: HomeShellScope(index: 4, select: (i) => selected = i, openMenu: () {}, child: const ProfileScreen()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(tester.takeException(), isNull);
    expect(find.text('Ines Khalifa'), findsOneWidget);
    expect(find.text('ines@exemple.test'), findsWidgets);
    expect(find.text('Email vérifié'), findsWidgets);
    expect(find.text('Pièces'), findsOneWidget);
    expect(find.text('Étoiles'), findsOneWidget);
    expect(find.text('5'), findsOneWidget, reason: '2 + 3 étoiles');
    expect(find.textContaining('Designer'), findsOneWidget, reason: '1 700 points : rang Designer');
    for (final entry in ['Mes pièces', 'Mes favoris', 'Paramètres', 'Aide & Support', 'À propos']) {
      expect(find.text(entry), findsOneWidget);
    }

    await tester.tap(find.text('Mes trophées'));
    expect(selected, 3, reason: 'les trophées ouvrent l\'onglet Jeu');

    await tester.tap(find.text('Mon budget total'));
    await tester.pumpAndSettle();
    expect(find.text('Répartition du budget'), findsOneWidget);
    expect(find.text('Salon'), findsOneWidget);
    expect(find.text('Chambre'), findsOneWidget);
    Navigator.of(tester.element(find.text('Répartition du budget'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Paramètres'));
    await tester.pumpAndSettle();
    expect(find.text('Changer mon mot de passe'), findsOneWidget);
    for (final row in ['Notifications', 'Langue', 'Thème', 'Se déconnecter']) {
      expect(find.text(row), findsWidgets, reason: row);
    }
    expect(find.text('Mes favoris'), findsOneWidget, reason: 'favoris accessibles depuis les paramètres');
  });
}
