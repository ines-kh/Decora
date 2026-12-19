import 'package:cross_file/cross_file.dart';
import 'package:decora/core/di/locator.dart';
import 'package:decora/models/app_user.dart';
import 'package:decora/models/furniture_item.dart';
import 'package:decora/models/room.dart';
import 'package:decora/planner/layout.dart';
import 'package:decora/planner/layout_advisor.dart';
import 'package:decora/planner/openings.dart';
import 'package:decora/planner/planner_controller.dart';
import 'package:decora/repositories/interfaces/auth_repository.dart';
import 'package:decora/repositories/interfaces/item_repository.dart';
import 'package:decora/repositories/interfaces/profile_repository.dart';
import 'package:decora/repositories/interfaces/room_repository.dart';
import 'package:decora/services/cloudinary_service.dart';
import 'package:decora/viewmodels/profile_viewmodel.dart';
import 'package:decora/viewmodels/rooms_viewmodel.dart';
import 'package:decora/views/planner/planner_view.dart';
import 'package:decora/views/rooms/rooms_screen.dart';
import 'package:flutter/gestures.dart';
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

FurnitureItem _bed({double? x, double? z}) => FurnitureItem(
  id: 'lit',
  roomId: 'r1',
  name: 'Grand lit',
  category: 'Lit',
  price: 900,
  widthCm: 160,
  depthCm: 200,
  heightCm: 100,
  posX: x,
  posZ: z,
  createdAt: DateTime(2026),
);

class _Auth implements AuthRepository {
  @override
  AppUser? get currentUser => _user;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoAi implements LayoutAdvisor {
  @override
  Future<LayoutSuggestion> suggest({
    required RoomSpace room,
    required String style,
    required String type,
    required List<PlanItem> items,
    List<RoomOpening> openings = const [],
  }) async => throw Exception('hors ligne');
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
  final List<FurnitureItem> updated = [];
  _Items(this.items);

  @override
  Stream<List<FurnitureItem>> watchItems(String uid, String roomId) => Stream.value(items);
  @override
  Future<void> addItem(String uid, FurnitureItem item) async {}
  @override
  Future<void> updateItem(String uid, FurnitureItem item) async => updated.add(item);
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

PlanItem _plan(String id, String category, double w, double d, [Placement? at]) =>
    PlanItem(id: id, name: id, category: category, width: w, depth: d, height: 80, placement: at);

void main() {
  group('vue 3D', () {
    Future<PlannerController> open(WidgetTester tester, List<PlanItem> items) async {
      tester.view.physicalSize = const Size(900, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = PlannerController(room: const RoomSpace(400, 500), items: items);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: PlannerView(controller: c)),
        ),
      );
      await tester.pump();
      return c;
    }

    testWidgets('la scène s\'affiche avec le plateau des meubles à placer', (tester) async {
      await open(tester, [
        _plan('Grand lit', 'Lit', 160, 200),
        _plan('Table', 'Table', 100, 100, const Placement(200, 250)),
      ]);
      expect(tester.takeException(), isNull);
      expect(find.text('Meubles de la pièce · 1/2 placés'), findsOneWidget);
      expect(find.text('Grand lit'), findsOneWidget);
    });

    testWidgets('toucher un meuble du plateau le place dans la pièce', (tester) async {
      final c = await open(tester, [_plan('Grand lit', 'Lit', 160, 200)]);
      await tester.tap(find.text('Grand lit'));
      await tester.pump();
      expect(c.placed, hasLength(1));
      expect(find.text('À placer'), findsNothing, reason: 'le meuble est dans la pièce');
      expect(find.text('Meubles de la pièce · 1/1 placés'), findsOneWidget);
      expect(find.byTooltip('Retirer de la pièce'), findsOneWidget, reason: 'le meuble posé est sélectionné');
    });

    testWidgets('glisser un meuble de la liste le pose à l\'endroit choisi', (tester) async {
      final c = await open(tester, [_plan('Table', 'Table', 100, 100)]);
      final drag = await tester.startGesture(tester.getCenter(find.text('Table')));
      await tester.pump(const Duration(milliseconds: 400));
      await drag.moveTo(const Offset(450, 500));
      await tester.pump();
      await drag.up();
      await tester.pump();
      expect(c.placed, hasLength(1));
      expect(c.selectedId, 'Table');
    });

    testWidgets('glisser dans le vide tourne la pièce, la molette zoome', (tester) async {
      final c = await open(tester, [_plan('Grand lit', 'Lit', 160, 200, const Placement(200, 250))]);
      final yaw = c.camera.yaw;
      final distance = c.camera.distance;
      await tester.dragFrom(const Offset(40, 90), const Offset(160, 0));
      await tester.pump();
      expect(c.camera.yaw, isNot(yaw));

      final mouse = TestPointer(1, PointerDeviceKind.mouse)..hover(const Offset(300, 300));
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, -200)));
      await tester.pump();
      expect(c.camera.distance, lessThan(distance));
    });

    testWidgets('« Agencer pour moi » place les meubles et l\'IA propose une idée à appliquer', (tester) async {
      tester.view.physicalSize = const Size(900, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = PlannerController(
        room: const RoomSpace(400, 500),
        items: [_plan('Grand lit', 'Lit', 160, 200), _plan('Armoire', 'Armoire', 100, 55)],
        advisor: _NoAi(),
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlannerView(
              controller: c,
              extraActions: PlannerHelpers(controller: c),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Idées de l\'IA'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Idée d\'aménagement'), findsOneWidget, reason: 'repli sur l\'agencement automatique');
      await tester.tap(find.text('Appliquer dans la pièce'));
      await tester.pumpAndSettle();
      expect(c.placed, hasLength(2));
      c.clearAll();
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Agencer pour moi'));
      await tester.pump();
      expect(c.placed, hasLength(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('les boutons de rotation tournent le meuble choisi', (tester) async {
      final c = await open(tester, [_plan('Grand lit', 'Lit', 160, 200, const Placement(200, 250))]);
      c.select('Grand lit');
      await tester.pump();
      await tester.tap(find.byTooltip('Tourner de 90° à droite'));
      await tester.pump();
      expect(c.selected!.placement!.rotationDeg, 90);
    });
  });

  group('depuis la fiche d\'une pièce', () {
    setUp(() async => locator.reset());

    testWidgets('la position d\'un meuble placé en 3D est enregistrée', (tester) async {
      final items = _Items([_bed()]);
      locator
        ..registerSingleton<RoomRepository>(_Rooms())
        ..registerSingleton<ItemRepository>(items)
        ..registerSingleton<LayoutAdvisor>(_NoAi())
        ..registerSingleton<AuthRepository>(_Auth())
        ..registerSingleton<CloudinaryService>(CloudinaryService());
      await initializeDateFormatting('fr_FR');
      tester.view.physicalSize = const Size(900, 2200);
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
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Voir ma pièce en 3D'), findsOneWidget);
      expect(find.textContaining('0 / 1 meubles placés'), findsOneWidget);

      await tester.tap(find.text('Voir ma pièce en 3D'));
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Vue 3D · Test'), findsOneWidget);

      await tester.tap(find.text('Grand lit'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.takeException(), isNull);
      expect(items.updated, hasLength(1), reason: 'la place a été enregistrée dans la base');
      final saved = items.updated.single;
      expect(saved.isPlaced, isTrue);
      expect(saved.posX, inInclusiveRange(80, 320));
      expect(saved.posZ, inInclusiveRange(100, 400));
    });
  });
}
