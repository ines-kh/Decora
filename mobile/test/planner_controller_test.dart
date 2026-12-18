import 'package:decora/models/furniture_item.dart';
import 'package:decora/planner/layout.dart';
import 'package:decora/planner/plan_adapter.dart';
import 'package:decora/planner/planner_controller.dart';
import 'package:decora/planner/vec3.dart';
import 'package:flutter_test/flutter_test.dart';

PlanItem _item(String id, String category, double w, double d, double h, [Placement? at]) =>
    PlanItem(id: id, name: id, category: category, width: w, depth: d, height: h, placement: at);

const _w = 400.0, _h = 700.0;

void main() {
  const room = RoomSpace(400, 500);

  PlannerController build(List<PlanItem> items, {List<List<PlanItem>>? saved}) =>
      PlannerController(room: room, items: items, onPersist: saved?.add);

  /// Position d'écran du centre du meuble (pour viser avec le doigt).
  Offset aim(PlannerController c, PlanItem item) {
    final p = item.placement!;
    final s = c.camera.project(Vec3(p.x, item.height / 2, p.z), _w, _h)!;
    return Offset(s.x, s.y);
  }

  group('caméra', () {
    test('glisser dans le vide fait tourner la pièce, sans rien déplacer', () {
      final bed = _item('lit', 'Lit', 160, 200, 100, const Placement(100, 120));
      final c = build([bed]);
      final yaw = c.camera.yaw;
      c.pointerDown(30, 30, _w, _h); // coin de l'écran : rien à cet endroit
      c.pointerMove(80, 30, 50, 0, _w, _h);
      c.pointerUp();
      expect(c.camera.yaw, isNot(yaw));
      expect(c.items.single.placement, bed.placement);
    });

    test('toucher le vide désélectionne', () {
      final bed = _item('lit', 'Lit', 160, 200, 100, const Placement(100, 120));
      final c = build([bed])..select('lit');
      c.pointerDown(20, 20, _w, _h);
      c.pointerUp();
      expect(c.selectedId, isNull);
    });
  });

  group('déplacer un meuble', () {
    test('toucher un meuble le sélectionne, le glisser le déplace puis l\'enregistre', () {
      final saved = <List<PlanItem>>[];
      final table = _item('table', 'Table', 100, 100, 75, const Placement(150, 150));
      final c = build([table], saved: saved);
      final from = aim(c, table);
      c.pointerDown(from.dx, from.dy, _w, _h);
      expect(c.selectedId, 'table');
      final to = c.camera.project(const Vec3(250, 37, 300), _w, _h)!;
      c.pointerMove(to.x, to.y, 0, 0, _w, _h);
      final moved = c.selected!.placement!;
      expect(moved.x, greaterThan(150));
      expect(moved.z, greaterThan(150));
      expect(saved, isEmpty, reason: 'rien n\'est enregistré tant que le doigt bouge');
      c.pointerUp();
      expect(saved, hasLength(1));
      expect(saved.single.single.id, 'table');
    });

    test('un meuble ne sort jamais de la pièce, même tiré très loin', () {
      final bed = _item('lit', 'Lit', 160, 200, 100, const Placement(200, 250));
      final c = build([bed]);
      final from = aim(c, bed);
      c.pointerDown(from.dx, from.dy, _w, _h);
      c.pointerMove(-5000, 4000, 0, 0, _w, _h);
      c.pointerUp();
      expect(LayoutEngine.isValid(room, c.items), isTrue);
    });

    test('un meuble ne traverse pas un autre meuble', () {
      final a = _item('a', 'Armoire', 100, 100, 200, const Placement(200, 250));
      final b = _item('b', 'Table', 100, 100, 75, const Placement(100, 100));
      final c = build([a, b]);
      final from = aim(c, b);
      c.pointerDown(from.dx, from.dy, _w, _h);
      final to = c.camera.project(const Vec3(205, 37, 250), _w, _h)!;
      c.pointerMove(to.x, to.y, 0, 0, _w, _h);
      c.pointerUp();
      expect(LayoutEngine.isValid(room, c.items), isTrue);
    });
  });

  group('actions', () {
    test('poser un meuble du plateau choisit une place libre et l\'enregistre', () {
      final saved = <List<PlanItem>>[];
      final c = build([_item('lit', 'Lit', 160, 200, 100)], saved: saved);
      expect(c.unplaced, hasLength(1));
      expect(c.place('lit'), isTrue);
      expect(c.unplaced, isEmpty);
      expect(c.selectedId, 'lit');
      expect(LayoutEngine.isValid(room, c.items), isTrue);
      expect(saved, hasLength(1));
    });

    test('quand il n\'y a plus de place, un message l\'explique', () {
      const tiny = RoomSpace(100, 100);
      final c = PlannerController(
        room: tiny,
        items: [_item('plein', 'Armoire', 100, 100, 200, const Placement(50, 50)), _item('neuf', 'Chaise', 40, 40, 90)],
      );
      expect(c.place('neuf'), isFalse);
      expect(c.notice, contains('Plus de place'));
    });

    test('tourner de 90° échange les dimensions occupées', () {
      final saved = <List<PlanItem>>[];
      final c = build([_item('lit', 'Lit', 160, 200, 100, const Placement(200, 250))], saved: saved)..select('lit');
      expect(c.rotateSelected(90), isTrue);
      expect(c.selected!.placement!.rotationDeg, 90);
      expect(saved, hasLength(1));
    });

    test('tourner est refusé s\'il n\'y a pas la place, avec un message', () {
      final a = _item('canape', 'Canapé', 200, 90, 80, const Placement(200, 50));
      final b = _item('table', 'Table', 100, 100, 75, const Placement(200, 160));
      final c = build([a, b])..select('canape');
      expect(c.rotateSelected(90), isFalse);
      expect(c.notice, contains('Pas assez de place'));
    });

    test('retirer un meuble de la pièce le remet dans le plateau', () {
      final saved = <List<PlanItem>>[];
      final c = build([_item('lit', 'Lit', 160, 200, 100, const Placement(200, 250))], saved: saved)..select('lit');
      c.removeSelected();
      expect(c.unplaced.single.id, 'lit');
      expect(c.selectedId, isNull);
      expect(saved.single.single.isPlaced, isFalse);
    });

    test('appliquer une disposition déplace les meubles concernés', () {
      final c = build([_item('lit', 'Lit', 160, 200, 100), _item('table', 'Table', 100, 100, 75)]);
      c.applyLayout({'lit': const Placement(100, 120), 'table': const Placement(300, 300)});
      expect(c.placed, hasLength(2));
    });

    test('tout ranger remet tous les meubles dans le plateau', () {
      final c = build([
        _item('lit', 'Lit', 160, 200, 100, const Placement(100, 120)),
        _item('t', 'Table', 100, 100, 75, const Placement(300, 300)),
      ]);
      c.clearAll();
      expect(c.placed, isEmpty);
      expect(c.unplaced, hasLength(2));
    });
  });

  group('lien avec les meubles enregistrés', () {
    FurnitureItem furniture({double w = 0, double d = 0, double h = 0, double? x, double? z, double? r}) =>
        FurnitureItem(
          id: 'f1',
          roomId: 'r1',
          name: 'Lit',
          category: 'Lit',
          price: 500,
          widthCm: w,
          depthCm: d,
          heightCm: h,
          posX: x,
          posZ: z,
          rotationDeg: r,
          createdAt: DateTime(2026),
        );

    test('un meuble sans dimensions reçoit des dimensions habituelles', () {
      final plan = furniture().toPlanItem();
      expect(plan.width, 160);
      expect(plan.depth, 200);
      expect(plan.isPlaced, isFalse);
    });

    test('les dimensions saisies sont respectées et la place est reprise', () {
      final plan = furniture(w: 140, d: 190, h: 90, x: 120, z: 130, r: 90).toPlanItem();
      expect(plan.width, 140);
      expect(plan.placement, const Placement(120, 130, 90));
    });

    test('enregistrer puis relire une place donne la même place', () {
      final stored = furniture().withPlacement(const Placement(210, 240, 180));
      expect(stored.toPlanItem().placement, const Placement(210, 240, 180));
      expect(stored.withPlacement(null).isPlaced, isFalse);
    });
  });
}
