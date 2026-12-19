import 'dart:ui';

import 'package:decora/planner/camera.dart';
import 'package:decora/planner/furniture_model.dart';
import 'package:decora/planner/layout.dart';
import 'package:decora/planner/openings.dart';
import 'package:decora/planner/scene_painter.dart';
import 'package:decora/planner/vec3.dart';
import 'package:flutter_test/flutter_test.dart';

PlanItem _item(String id, String category, double w, double d, double h, Placement at) =>
    PlanItem(id: id, name: id, category: category, width: w, depth: d, height: h, placement: at);

void main() {
  group('sélection d\'un meuble au toucher', () {
    final wardrobe = _item('armoire', 'Armoire', 100, 60, 200, const Placement(100, 100));
    final table = _item('table', 'Table', 120, 80, 75, const Placement(300, 300));

    test('un rayon qui descend sur le meuble le touche', () {
      const ray = Ray(Vec3(100, 400, 100), Vec3(0, -1, 0));
      expect(ItemPicker.hit(ray, wardrobe), closeTo(200, 0.001), reason: 'dessus de l\'armoire à 200 cm');
    });

    test('un rayon à côté ne touche rien', () {
      const ray = Ray(Vec3(250, 400, 100), Vec3(0, -1, 0));
      expect(ItemPicker.hit(ray, wardrobe), isNull);
    });

    test('la rotation est prise en compte', () {
      final turned = _item('armoire', 'Armoire', 100, 60, 200, const Placement(100, 100, 90));
      // tourné de 90° : 60 cm de large en x, 100 cm de profondeur en z
      expect(ItemPicker.hit(const Ray(Vec3(100, 400, 140), Vec3(0, -1, 0)), turned), isNotNull);
      expect(ItemPicker.hit(const Ray(Vec3(100, 400, 140), Vec3(0, -1, 0)), wardrobe), isNull);
    });

    test('le meuble le plus proche est choisi', () {
      final front = _item('devant', 'Autre', 50, 50, 50, const Placement(100, 100));
      final behind = _item('derriere', 'Autre', 50, 50, 50, const Placement(100, 100));
      const ray = Ray(Vec3(100, 400, 100), Vec3(0, -1, 0));
      expect(ItemPicker.pick(ray, [front, behind, table])?.id, 'devant');
    });

    test('en visant à l\'écran depuis n\'importe quel côté, on retrouve le meuble', () {
      final cam = OrbitCamera.framing(400, 500);
      for (final yaw in [0.3, 1.7, 3.2, 4.8]) {
        cam.yaw = yaw;
        final s = cam.project(const Vec3(100, 100, 100), 400, 700)!;
        final picked = ItemPicker.pick(cam.rayThrough(s.x, s.y, 400, 700), [wardrobe, table]);
        expect(picked?.id, 'armoire', reason: 'yaw $yaw');
      }
    });
  });

  group('portes et fenêtres', () {
    const room = RoomSpace(400, 500);

    test('un point du mur nord a z = 0, et celui du mur sud a z = longueur', () {
      const north = RoomOpening.door(WallSide.north, 100);
      const south = RoomOpening.door(WallSide.south, 100);
      expect(north.pointOnWall(room, 100, 0).z, 0);
      expect(south.pointOnWall(room, 100, 0).z, 500);
      expect(north.inward.z, 1);
      expect(south.inward.z, -1);
    });

    test('la zone libre devant une porte est à l\'intérieur de la pièce', () {
      for (final side in WallSide.values) {
        final door = RoomOpening.door(side, 200);
        final c = door.clearance(room);
        expect(c.x0, greaterThanOrEqualTo(-0.01), reason: '$side');
        expect(c.z0, greaterThanOrEqualTo(-0.01), reason: '$side');
        expect(c.x1, lessThanOrEqualTo(400.01), reason: '$side');
        expect(c.z1, lessThanOrEqualTo(500.01), reason: '$side');
        expect(c.x1 > c.x0 && c.z1 > c.z0, isTrue, reason: '$side');
      }
    });
  });

  group('modèles 3D', () {
    test('chaque catégorie a un modèle dont les pièces restent dans le meuble', () {
      for (final c in [
        'Lit',
        'Canapé',
        'Chaise',
        'Table',
        'Bureau',
        'Armoire',
        'Étagère',
        'Lampe',
        'Tapis',
        'Décoration',
        'Autre',
      ]) {
        final parts = FurnitureModels.forCategory(c);
        expect(parts, isNotEmpty, reason: c);
        for (final p in parts) {
          expect(p.x0 >= -0.5 && p.x1 <= 0.5 && p.x0 < p.x1, isTrue, reason: '$c x');
          expect(p.z0 >= -0.5 && p.z1 <= 0.52 && p.z0 < p.z1, isTrue, reason: '$c z');
          expect(p.y0 >= 0 && p.y0 < p.y1, isTrue, reason: '$c y');
        }
      }
    });
  });

  test('les objets du catalogue ont leur propre forme, contenue dans le meuble', () {
    for (final name in [
      'Fauteuil Damask',
      'Pouf en soie',
      'Canapé Velvet Glam',
      'Canapé Bois & Cuir',
      'Tasse en porcelaine',
      'Voiture miniature rétro',
      'Radio rétro',
      'Dragon en verre ambré',
      'Poisson sculpté',
      'Canard décoratif',
      'Renard décoratif (animé)',
      'Vase de fleurs en verre',
      'Photophore en verre',
      'Lanterne rétro',
      'Appareil photo vintage',
      'Panier en osier',
      'Plat irisé aux olives',
      'Réfrigérateur vitrine',
    ]) {
      final parts = FurnitureModels.forItem(name, 'Décoration');
      expect(parts, isNot(same(FurnitureModels.forCategory('Décoration'))), reason: name);
      for (final p in parts) {
        expect(p.x0 >= -0.5 && p.x1 <= 0.5 && p.x0 < p.x1, isTrue, reason: '$name x');
        expect(p.z0 >= -0.5 && p.z1 <= 0.5 && p.z0 < p.z1, isTrue, reason: '$name z');
        expect(p.y0 >= 0 && p.y1 <= 1 && p.y0 < p.y1, isTrue, reason: '$name y');
      }
    }
  });

  test('le rendu fait le tour complet de la pièce à 360° sans erreur', () {
    const room = RoomSpace(400, 500);
    final items = [
      _item('lit', 'Lit', 160, 200, 100, const Placement(100, 120)),
      _item('armoire', 'Armoire', 100, 60, 200, const Placement(340, 250, 270)),
      _item('canape', 'Canapé', 200, 90, 80, const Placement(200, 440, 180)),
      _item('tapis', 'Tapis', 200, 150, 2, const Placement(200, 300)),
    ];
    for (var step = 0; step < 36; step++) {
      final cam = OrbitCamera.framing(400, 500)..yaw = step * 2 * 3.14159 / 36;
      for (final pitch in [0.3, 0.8, 1.4]) {
        cam.pitch = pitch;
        final recorder = PictureRecorder();
        final canvas = Canvas(recorder);
        RoomScenePainter(
          camera: cam,
          room: room,
          items: items,
          selectedId: 'lit',
          showClearance: true,
          openings: const [RoomOpening.door(WallSide.south, 100), RoomOpening.window(WallSide.north, 200)],
        ).paint(canvas, const Size(400, 700));
        recorder.endRecording().dispose();
      }
    }
  });
}
