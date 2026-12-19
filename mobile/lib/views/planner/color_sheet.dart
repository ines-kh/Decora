import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../planner/planner_controller.dart';
import '../../planner/scene_painter.dart';

const kWallColors = [0xFFFFEBD6, 0xFFFFD6B0, 0xFFF4B183, 0xFFF6F3EE, 0xFFDCE7D5, 0xFFD3E3EE, 0xFFE9D5E6, 0xFFCDB8A4];
const kFloorColors = [0xFFEDC493, 0xFFD9A066, 0xFFB57A4A, 0xFF8A5A3C, 0xFFF1E3CF, 0xFFCFC8BF];

/// Feuille « Personnaliser » : couleur des murs et du sol, appliquée tout de suite à la pièce.
Future<void> showColorSheet(
  BuildContext context,
  PlannerController controller, {
  required void Function(int? wall, int? floor) onSave,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    barrierColor: Colors.black12, // la pièce reste visible pendant le choix
    builder: (context) => ListenableBuilder(
      listenable: controller,
      builder: (context, _) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Personnaliser', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              const Text('Murs', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              _Swatches(
                colors: kWallColors,
                selected: controller.wallColor ?? RoomScenePainter.defaultWall.toARGB32(),
                onPick: (c) => controller.paintRoom(wall: c),
              ),
              const SizedBox(height: 14),
              const Text('Sol', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              _Swatches(
                colors: kFloorColors,
                selected: controller.floorColor ?? RoomScenePainter.defaultFloor.toARGB32(),
                onPick: (c) => controller.paintRoom(floor: c),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Appliquer')),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  onSave(controller.wallColor, controller.floorColor);
}

class _Swatches extends StatelessWidget {
  final List<int> colors;
  final int selected;
  final ValueChanged<int> onPick;
  const _Swatches({required this.colors, required this.selected, required this.onPick});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10,
    runSpacing: 10,
    children: [
      for (final c in colors)
        InkWell(
          key: ValueKey('swatch-$c'),
          customBorder: const CircleBorder(),
          onTap: () => onPick(c),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Color(c),
              shape: BoxShape.circle,
              border: Border.all(
                color: c == selected ? AppColors.primary : AppColors.hairline,
                width: c == selected ? 3 : 1,
              ),
            ),
          ),
        ),
    ],
  );
}
