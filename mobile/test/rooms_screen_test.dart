import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:decora/core/di/locator.dart';
import 'package:decora/models/app_user.dart';
import 'package:decora/models/furniture_item.dart';
import 'package:decora/models/room.dart';
import 'package:decora/repositories/interfaces/auth_repository.dart';
import 'package:decora/repositories/interfaces/item_repository.dart';
import 'package:decora/repositories/interfaces/profile_repository.dart';
import 'package:decora/repositories/interfaces/room_repository.dart';
import 'package:decora/services/cloudinary_service.dart';
import 'package:decora/viewmodels/profile_viewmodel.dart';
import 'package:decora/viewmodels/rooms_viewmodel.dart';
import 'package:decora/views/rooms/rooms_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

const _user = AppUser(uid: 'u1', email: 'a@b.c', displayName: 'Ines', emailVerified: true);

final _room = Room(
  id: 'r1',
  name: 'Test',
  type: RoomType.salon,
  widthCm: 400,
  lengthCm: 500,
  budget: 3500,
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
  Stream<List<Room>> watchRooms(String uid) => Stream.value([_room]);
  @override
  Stream<Room?> watchRoom(String uid, String roomId) => Stream.value(_room);
  @override
  Future<String> addRoom(String uid, Room room) async => 'r2';
  @override
  Future<void> updateRoom(String uid, Room room) async {}
  @override
  Future<void> deleteRoom(String uid, String roomId) async {}
}

class _Items implements ItemRepository {
  final List<FurnitureItem> items;
  _Items([this.items = const []]);

  @override
  Stream<List<FurnitureItem>> watchItems(String uid, String roomId) => Stream.value(items);
  @override
  Future<void> addItem(String uid, FurnitureItem item) async {}
  @override
  Future<void> updateItem(String uid, FurnitureItem item) async {}
  @override
  Future<void> deleteItem(String uid, String roomId, String itemId) async {}
}

class _Profile implements ProfileRepository {
  @override
  Stream<AppUser?> watchProfile(String uid) => const Stream.empty();
  @override
  Future<void> updateDisplayName(String uid, String name) async {}
  @override
  Future<String> updatePhoto(String uid, XFile image) async => '';
}

void main() {
  setUp(() async {
    await locator.reset();
    locator
      ..registerSingleton<RoomRepository>(_Rooms())
      ..registerSingleton<ItemRepository>(_Items())
      ..registerSingleton<AuthRepository>(_Auth())
      ..registerSingleton<CloudinaryService>(CloudinaryService());
  });

  testWidgets('ouvrir une pièce se fait sans erreur (Material présent pendant l\'animation)', (tester) async {
    await initializeDateFormatting('fr_FR');
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => RoomsViewModel(_Rooms(), _Auth(), CloudinaryService())),
          ChangeNotifierProvider(create: (_) => ProfileViewModel(_Profile(), _Auth())),
        ],
        child: const MaterialApp(home: RoomsScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Test'), findsOneWidget);

    await tester.tap(find.text('Test'));
    // Chaque étape de l'animation d'ouverture doit se construire sans exception.
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.takeException(), isNull, reason: 'image $i de l\'animation');
    }
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Aucun meuble'), findsOneWidget, reason: 'la pièce est ouverte');
  });

  testWidgets('le détail de la pièce montre ce qu\'il reste du budget et la répartition', (tester) async {
    final now = DateTime(2026);
    FurnitureItem item(String id, double price, ItemStatus status) => FurnitureItem(
      id: id,
      roomId: 'r1',
      name: 'Meuble $id',
      category: 'Table',
      price: price,
      status: status,
      createdAt: now,
    );
    await locator.unregister<ItemRepository>();
    locator.registerSingleton<ItemRepository>(
      _Items([
        item('a', 100, ItemStatus.owned),
        item('b', 300, ItemStatus.bought),
        item('c', 600, ItemStatus.wishlist),
      ]),
    );
    await initializeDateFormatting('fr_FR');
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => RoomsViewModel(_Rooms(), _Auth(), CloudinaryService())),
          ChangeNotifierProvider(create: (_) => ProfileViewModel(_Profile(), _Auth())),
        ],
        child: const MaterialApp(home: RoomsScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Test'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(tester.takeException(), isNull);
    expect(find.text('Il reste'), findsOneWidget, reason: '3 500 − 900 = 2 600 DT');
    expect(find.textContaining('26 % du budget utilisé'), findsOneWidget);
    expect(find.text('Acheté'), findsWidgets);
    expect(find.text('À acheter'), findsWidgets);
    expect(find.text('1 meuble'), findsOneWidget, reason: 'un meuble déjà possédé');
    expect(find.text('4 × 5 m'), findsOneWidget, reason: 'dimensions en mètres');
  });
}
