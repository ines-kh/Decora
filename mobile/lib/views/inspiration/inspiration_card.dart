import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../inspiration/inspirations.dart';
import '../../planner/camera.dart';
import '../../planner/scene_painter.dart';
import '../../viewmodels/favorites_viewmodel.dart';
import 'favorite_button.dart';

/// Caméra qui cadre un exemple d'aménagement.
OrbitCamera inspirationCamera(Inspiration s, {double zoom = 1}) {
  final cam = OrbitCamera.framing(s.room.width, s.room.length);
  cam.zoom(zoom);
  return cam;
}

RoomScenePainter inspirationPainter(Inspiration s, OrbitCamera camera, {bool showDimensions = true}) =>
    RoomScenePainter(
      showDimensions: showDimensions,
      camera: camera,
      room: s.room,
      items: s.planItems(),
      openings: s.openings,
      wallColor: Color(s.wallColor),
      floorColor: Color(s.floorColor),
    );

/// Aperçu fixe d'un exemple : la pièce dessinée en 3D, son nom et le cœur.
class InspirationCard extends StatelessWidget {
  final Inspiration inspiration;
  final VoidCallback onTap;
  const InspirationCard({super.key, required this.inspiration, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: AppColors.primary.withValues(alpha: 0.25),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: const Color(0xFFFFEFE0),
                    child: ClipRect(
                      child: CustomPaint(
                        painter: inspirationPainter(
                          inspiration,
                          inspirationCamera(inspiration, zoom: 1.3),
                          showDimensions: false,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: FavoriteButton(favoriteKey: FavoritesViewModel.inspirationKey(inspiration.id)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    inspiration.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                  Text(
                    '${inspiration.sizeLabel} · ${inspiration.style}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
