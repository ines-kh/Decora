import 'package:flutter/material.dart';

import '../../planner/camera.dart';
import '../../planner/layout.dart';
import '../../planner/openings.dart';
import '../../planner/scene_painter.dart';
import '../../core/theme/app_theme.dart';

/// Aperçu 3D de la pièce vide, mis à jour pendant la saisie des dimensions.
class RoomPreview extends StatelessWidget {
  final String widthText;
  final String lengthText;
  const RoomPreview({super.key, required this.widthText, required this.lengthText});

  /// Dimension saisie en mètres → cm ; valeur par défaut tant qu'elle n'est pas plausible.
  static double toCm(String text, double fallback) {
    final m = double.tryParse(text.trim().replaceAll(',', '.'));
    return m == null || m < 1 || m > 20 ? fallback : m * 100;
  }

  @override
  Widget build(BuildContext context) {
    final room = RoomSpace(toCm(widthText, 400), toCm(lengthText, 300));
    final camera = OrbitCamera.framing(room.width, room.length)..zoom(1.1);
    return Container(
      height: 190,
      decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        size: Size.infinite,
        painter: RoomScenePainter(
          camera: camera,
          room: room,
          items: const [],
          openings: [RoomOpening.window(WallSide.north, room.width / 2), RoomOpening.door(WallSide.west, 70)],
        ),
      ),
    );
  }
}
