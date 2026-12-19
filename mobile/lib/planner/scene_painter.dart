import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'camera.dart';
import 'furniture_model.dart';
import 'layout.dart';
import 'openings.dart';
import 'vec3.dart';

class _Face {
  final List<Vec3> points;
  final Color color;
  final double depth;
  const _Face(this.points, this.color, this.depth);
}

/// Dessine la pièce en 3D : sol, murs, portes, fenêtres et meubles vus par la caméra.
class RoomScenePainter extends CustomPainter {
  final OrbitCamera camera;
  final RoomSpace room;
  final List<PlanItem> items;
  final List<RoomOpening> openings;
  final String? selectedId;
  final bool showClearance;
  final Color wallColor;
  final Color floorColor;
  final bool showDimensions;

  static const defaultWall = Color(0xFFFFEBD6);
  static const defaultFloor = Color(0xFFEDC493);

  RoomScenePainter({
    required this.camera,
    required this.room,
    required this.items,
    this.openings = const [],
    this.selectedId,
    this.showClearance = false,
    this.wallColor = defaultWall,
    this.floorColor = defaultFloor,
    this.showDimensions = true,
    super.repaint,
  });

  static const _light = Vec3(-0.45, 0.8, 0.4);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    ui.Offset? pt(Vec3 p) {
      final s = camera.project(p, w, h);
      return s == null ? null : ui.Offset(s.x, s.y);
    }

    Path? polygon(List<Vec3> pts) {
      final path = Path();
      for (var i = 0; i < pts.length; i++) {
        final o = pt(pts[i]);
        if (o == null) return null;
        i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      return path..close();
    }

    void fill(List<Vec3> pts, Color color, {Color? stroke, double strokeWidth = 1}) {
      final path = polygon(pts);
      if (path == null) return;
      canvas.drawPath(path, Paint()..color = color);
      if (stroke != null) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth
            ..color = stroke,
        );
      }
    }

    final cam = camera.position;
    final W = room.width, L = room.length, H = RoomSpace.wallHeight;

    // --- Sol
    fill([Vec3(0, 0, 0), Vec3(W, 0, 0), Vec3(W, 0, L), Vec3(0, 0, L)], floorColor);
    final plank = Paint()
      ..color = const Color(0x22000000)
      ..strokeWidth = 1;
    for (var x = 40.0; x < W; x += 40) {
      final a = pt(Vec3(x, 0, 0)), b = pt(Vec3(x, 0, L));
      if (a != null && b != null) canvas.drawLine(a, b, plank);
    }

    // --- Murs : on ne dessine que ceux qu'on voit de l'intérieur
    final walls = <(WallSide, Vec3, Vec3, Vec3, Vec3, Vec3)>[
      (WallSide.north, Vec3(0, 0, 0), Vec3(W, 0, 0), Vec3(W, H, 0), Vec3(0, H, 0), const Vec3(0, 0, 1)),
      (WallSide.south, Vec3(0, 0, L), Vec3(W, 0, L), Vec3(W, H, L), Vec3(0, H, L), const Vec3(0, 0, -1)),
      (WallSide.west, Vec3(0, 0, 0), Vec3(0, 0, L), Vec3(0, H, L), Vec3(0, H, 0), const Vec3(1, 0, 0)),
      (WallSide.east, Vec3(W, 0, 0), Vec3(W, 0, L), Vec3(W, H, L), Vec3(W, H, 0), const Vec3(-1, 0, 0)),
    ];
    final visibleWalls = walls.where((wl) => wl.$6.dot(cam - wl.$2) > 0).toList()
      ..sort((a, b) => _dist(cam, b.$2 + b.$4).compareTo(_dist(cam, a.$2 + a.$4)));
    for (final wl in visibleWalls) {
      final shade = 0.82 + 0.18 * math.max(0, wl.$6.dot(_light.normalized()));
      fill([wl.$2, wl.$3, wl.$4, wl.$5], _scale(wallColor, shade), stroke: const Color(0x33000000));
      // plinthe
      final a = wl.$2, b = wl.$3;
      fill([a, b, b + Vec3(0, 9, 0), a + Vec3(0, 9, 0)], _scale(const Color(0xFFC98A63), shade));
    }

    // --- Portes et fenêtres
    for (final op in openings) {
      if (!visibleWalls.any((wl) => wl.$1 == op.wall)) continue;
      final a = op.center - op.width / 2, b = op.center + op.width / 2;
      List<Vec3> quad(double inset, double grow) => [
        op.pointOnWall(room, a - grow, op.bottom - grow, inset),
        op.pointOnWall(room, b + grow, op.bottom - grow, inset),
        op.pointOnWall(room, b + grow, op.bottom + op.height + grow, inset),
        op.pointOnWall(room, a - grow, op.bottom + op.height + grow, inset),
      ];
      if (op.isDoor) {
        fill(quad(1.2, 4), const Color(0xFFFFFFFF));
        fill(quad(1.8, 0), const Color(0xFF8D5A3B), stroke: const Color(0x55000000));
        final knob = op.pointOnWall(room, b - 12, 100, 2.4);
        final k = pt(knob);
        if (k != null) canvas.drawCircle(k, 3.5, Paint()..color = const Color(0xFFFFD54F));
      } else {
        fill(quad(1.2, 5), const Color(0xFFFFFFFF));
        fill(quad(1.8, 0), const Color(0xFF9ED8FF), stroke: const Color(0x66000000));
        final mid = op.center;
        final top = op.bottom + op.height;
        final cross = Paint()
          ..color = const Color(0xFFFFFFFF)
          ..strokeWidth = 2.5;
        final v1 = pt(op.pointOnWall(room, mid, op.bottom, 2.4)), v2 = pt(op.pointOnWall(room, mid, top, 2.4));
        final h1 = pt(op.pointOnWall(room, a, op.bottom + op.height / 2, 2.4));
        final h2 = pt(op.pointOnWall(room, b, op.bottom + op.height / 2, 2.4));
        if (v1 != null && v2 != null) canvas.drawLine(v1, v2, cross);
        if (h1 != null && h2 != null) canvas.drawLine(h1, h2, cross);
      }
    }

    // --- Zone à laisser libre devant les portes
    if (showClearance) {
      for (final op in openings.where((o) => o.isDoor)) {
        final c = op.clearance(room);
        fill(
          [Vec3(c.x0, 0.5, c.z0), Vec3(c.x1, 0.5, c.z0), Vec3(c.x1, 0.5, c.z1), Vec3(c.x0, 0.5, c.z1)],
          const Color(0x3314935A),
          stroke: const Color(0xAA14935A),
          strokeWidth: 1.5,
        );
      }
    }

    // --- Ombres au sol et surbrillance du meuble sélectionné
    final placed = items.where((i) => i.isPlaced).toList();
    for (final item in placed) {
      final e = item.halfExtents();
      final p = item.placement!;
      final pad = item.isRug ? 0.0 : 5.0;
      final quad = [
        Vec3(p.x - e.hx - pad, 0.3, p.z - e.hz - pad),
        Vec3(p.x + e.hx + pad, 0.3, p.z - e.hz - pad),
        Vec3(p.x + e.hx + pad, 0.3, p.z + e.hz + pad),
        Vec3(p.x - e.hx - pad, 0.3, p.z + e.hz + pad),
      ];
      if (!item.isRug) fill(quad, const Color(0x24000000));
      if (item.id == selectedId) {
        fill(quad, const Color(0x55FF6B00), stroke: const Color(0xFFFF6B00), strokeWidth: 2.5);
      }
    }

    // --- Meubles : toutes les faces visibles, de la plus lointaine à la plus proche
    final faces = <_Face>[];
    for (final item in placed) {
      final t = ItemTransform(item.placement!);
      for (final part in FurnitureModels.forItem(item.name, item.category)) {
        _addBox(faces, t, item, part);
      }
    }
    faces.sort((a, b) => b.depth.compareTo(a.depth));
    for (final f in faces) {
      fill(f.points, f.color, stroke: const Color(0x2A000000), strokeWidth: 0.8);
    }

    // --- Cotes de la pièce et nom du meuble choisi
    if (showDimensions) {
      _label(canvas, pt(Vec3(W / 2, 0, L + 38)), '${_m(W)} m');
      _label(canvas, pt(Vec3(W + 38, 0, L / 2)), '${_m(L)} m');
    }
    for (final item in placed.where((i) => i.id == selectedId)) {
      final p = item.placement!;
      _label(canvas, pt(Vec3(p.x, item.height + 22, p.z)), item.name, strong: true);
    }
  }

  void _addBox(List<_Face> out, ItemTransform t, PlanItem item, ModelPart m) {
    final xs = [m.x0 * item.width, m.x1 * item.width];
    final ys = [m.y0 * item.height, m.y1 * item.height];
    final zs = [m.z0 * item.depth, m.z1 * item.depth];
    Vec3 c(int i, int j, int k) => t.toWorld(xs[i], ys[j], zs[k]);
    final cam = camera.position;
    final light = _light.normalized();
    void add(List<Vec3> pts, Vec3 localNormal) {
      final n = t.dirToWorld(localNormal);
      final center = (pts[0] + pts[1] + pts[2] + pts[3]) * 0.25;
      if (n.dot(cam - center) <= 0) return;
      final s = camera.project(center, 1, 1);
      if (s == null) return;
      out.add(_Face(pts, _scale(m.color, 0.5 + 0.5 * math.max(0, n.dot(light))), s.depth));
    }

    add([c(1, 0, 0), c(1, 1, 0), c(1, 1, 1), c(1, 0, 1)], const Vec3(1, 0, 0));
    add([c(0, 0, 0), c(0, 0, 1), c(0, 1, 1), c(0, 1, 0)], const Vec3(-1, 0, 0));
    add([c(0, 1, 0), c(0, 1, 1), c(1, 1, 1), c(1, 1, 0)], const Vec3(0, 1, 0));
    add([c(0, 0, 1), c(1, 0, 1), c(1, 1, 1), c(0, 1, 1)], const Vec3(0, 0, 1));
    add([c(0, 0, 0), c(0, 1, 0), c(1, 1, 0), c(1, 0, 0)], const Vec3(0, 0, -1));
  }

  void _label(Canvas canvas, ui.Offset? at, String text, {bool strong = false}) {
    if (at == null) return;
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: strong ? Colors.white : const Color(0xFF3A1A08),
          fontSize: strong ? 12.5 : 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final r = Rect.fromCenter(center: at, width: tp.width + 14, height: tp.height + 6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(10)),
      Paint()..color = strong ? const Color(0xFFFF6B00) : const Color(0xE6FFFFFF),
    );
    tp.paint(canvas, Offset(r.left + 7, r.top + 3));
  }

  static double _dist(Vec3 a, Vec3 b) => (a - b).length;

  static String _m(double cm) => (cm / 100).toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '').replaceAll('.', ',');

  static Color _scale(Color c, double k) => Color.from(
    alpha: c.a,
    red: (c.r * k).clamp(0.0, 1.0),
    green: (c.g * k).clamp(0.0, 1.0),
    blue: (c.b * k).clamp(0.0, 1.0),
  );

  @override
  bool shouldRepaint(RoomScenePainter old) => true;
}
