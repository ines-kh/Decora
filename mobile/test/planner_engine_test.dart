import 'dart:math' as math;

import 'package:decora/planner/camera.dart';
import 'package:decora/planner/layout.dart';
import 'package:decora/planner/vec3.dart';
import 'package:flutter_test/flutter_test.dart';

PlanItem _item(String id, String category, double w, double d, {double h = 80, Placement? at}) =>
    PlanItem(id: id, name: id, category: category, width: w, depth: d, height: h, placement: at);

void main() {
  group('caméra à 360°', () {
    test('tourner indéfiniment ne bloque jamais, l\'angle reste dans un tour', () {
      final cam = OrbitCamera();
      for (var i = 0; i < 500; i++) {
        cam.orbit(37, 0);
        expect(cam.yaw, inInclusiveRange(0, 2 * math.pi));
      }
      cam.orbit(-9999, 0);
      expect(cam.yaw, inInclusiveRange(0, 2 * math.pi));
    });

    test('l\'inclinaison et le zoom restent dans leurs limites', () {
      final cam = OrbitCamera();
      cam.orbit(0, 100000);
      expect(cam.pitch, OrbitCamera.maxPitch);
      cam.orbit(0, -100000);
      expect(cam.pitch, OrbitCamera.minPitch);
      cam.zoom(1000);
      expect(cam.distance, OrbitCamera.minDistance);
      cam.zoom(0.0001);
      expect(cam.distance, OrbitCamera.maxDistance);
    });

    test('une grande pièce peut être dézoomée en entier', () {
      final cam = OrbitCamera.framing(1000, 2000);
      expect(cam.distance, greaterThan(OrbitCamera.maxDistance));
      cam.zoom(0.0001);
      expect(cam.distance, cam.farLimit);
      cam.zoom(1000);
      expect(cam.distance, OrbitCamera.minDistance);
    });

    test('le point visé apparaît au centre de l\'écran', () {
      final cam = OrbitCamera(target: const Vec3(200, 70, 250));
      final p = cam.project(cam.target, 400, 800)!;
      expect(p.x, closeTo(200, 0.01));
      expect(p.y, closeTo(400, 0.01));
    });

    test('un point derrière la caméra n\'est pas projeté', () {
      final cam = OrbitCamera();
      final behind = cam.position + (cam.position - cam.target).normalized() * 100;
      expect(cam.project(behind, 400, 800), isNull);
    });

    test('un point du sol touché à l\'écran retombe au bon endroit (aller-retour)', () {
      for (final yaw in [0.0, 1.0, 2.5, 4.0, 5.9]) {
        final cam = OrbitCamera.framing(400, 500)..yaw = yaw;
        const floorPoint = Vec3(130, 0, 310);
        final s = cam.project(floorPoint, 400, 700)!;
        final back = cam.rayThrough(s.x, s.y, 400, 700).hitHorizontalPlane(0)!;
        expect(back.x, closeTo(130, 0.5), reason: 'yaw $yaw');
        expect(back.z, closeTo(310, 0.5), reason: 'yaw $yaw');
      }
    });

    test('le cadrage s\'adapte à la taille de la pièce', () {
      expect(OrbitCamera.framing(800, 900).distance, greaterThan(OrbitCamera.framing(300, 300).distance));
    });
  });

  group('placement dans la pièce', () {
    const room = RoomSpace(400, 500);

    test('un meuble est gardé à l\'intérieur de la pièce', () {
      final bed = _item('lit', 'Lit', 160, 200);
      final p = LayoutEngine.clamp(room, bed, const Placement(-50, 9999));
      expect(p.x, 80);
      expect(p.z, 400);
    });

    test('la rotation à 90° échange largeur et profondeur', () {
      final bed = _item('lit', 'Lit', 160, 200);
      final e = bed.halfExtents(90);
      expect(e.hx, closeTo(100, 0.001));
      expect(e.hz, closeTo(80, 0.001));
    });

    test('un meuble proche d\'un mur s\'y colle', () {
      final wardrobe = _item('armoire', 'Armoire', 100, 60);
      final p = LayoutEngine.snapToWalls(room, wardrobe, const Placement(58, 250));
      expect(p.x, 50, reason: 'collé au mur de gauche');
      expect(
        LayoutEngine.snapToWalls(room, wardrobe, const Placement(200, 250)).x,
        200,
        reason: 'loin des murs : inchangé',
      );
    });

    test('deux meubles ne peuvent pas se chevaucher, mais un tapis ne gêne pas', () {
      final table = _item('table', 'Table', 100, 100, at: const Placement(200, 250));
      final chair = _item('chaise', 'Chaise', 40, 40);
      final rug = _item('tapis', 'Tapis', 200, 150, h: 2, at: const Placement(200, 250));
      expect(LayoutEngine.collides(chair, const Placement(210, 260), [table]), isTrue);
      expect(LayoutEngine.collides(chair, const Placement(300, 400), [table]), isFalse);
      expect(LayoutEngine.collides(chair, const Placement(210, 260), [rug]), isFalse);
    });

    test('en poussant un meuble contre un autre, il glisse au lieu de le traverser', () {
      final wall = _item('armoire', 'Armoire', 100, 100, at: const Placement(300, 250));
      final box = _item('caisse', 'Autre', 50, 50, at: const Placement(150, 100));
      final moved = LayoutEngine.move(room, box, const Placement(280, 250), [wall]);
      expect(LayoutEngine.collides(box, moved, [wall]), isFalse);
    });

    test('un meuble ne peut pas tourner s\'il touche un voisin', () {
      final a = _item('canape', 'Canapé', 200, 90, at: const Placement(200, 100));
      final b = _item('table', 'Table', 100, 100, at: const Placement(200, 200));
      expect(LayoutEngine.rotate(room, a, 90, [b]), isNull);
      expect(LayoutEngine.rotate(room, a, 180, [b])?.rotationDeg, 180);
    });

    test('une place libre est toujours trouvée quand il y en a une', () {
      const small = RoomSpace(300, 300);
      final placed = [for (var i = 0; i < 3; i++) _item('m$i', 'Table', 100, 100, at: Placement(50 + i * 100.0, 50))];
      final newcomer = _item('neuf', 'Chaise', 50, 50);
      final spot = LayoutEngine.findFreeSpot(small, newcomer, placed)!;
      expect(LayoutEngine.collides(newcomer, spot, placed), isFalse);
      expect(LayoutEngine.isValid(small, [...placed, newcomer.withPlacement(spot)]), isTrue);
    });

    test('aucune place si la pièce est pleine', () {
      const tiny = RoomSpace(100, 100);
      final full = _item('plein', 'Armoire', 100, 100, at: const Placement(50, 50));
      expect(LayoutEngine.findFreeSpot(tiny, _item('x', 'Chaise', 40, 40), [full]), isNull);
    });

    test('isValid détecte un meuble qui sort de la pièce ou un chevauchement', () {
      final ok = _item('a', 'Table', 100, 100, at: const Placement(100, 100));
      final out = _item('b', 'Table', 100, 100, at: const Placement(380, 100));
      final overlap = _item('c', 'Table', 100, 100, at: const Placement(130, 110));
      expect(LayoutEngine.isValid(room, [ok]), isTrue);
      expect(LayoutEngine.isValid(room, [out]), isFalse);
      expect(LayoutEngine.isValid(room, [ok, overlap]), isFalse);
    });
  });
}
