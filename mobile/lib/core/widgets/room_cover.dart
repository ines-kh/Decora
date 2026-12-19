import 'package:flutter/material.dart';

import '../../models/room.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

/// Couleurs de chaque type de pièce (utilisées quand la pièce n'a pas de photo).
extension RoomTypeStyle on RoomType {
  List<Color> get colors => switch (this) {
    RoomType.chambre => const [Color(0xFFFFC48A), Color(0xFFFF8A3D)],
    RoomType.salon => const [AppColors.orange, AppColors.primary],
    RoomType.bureau => const [Color(0xFFD9A273), Color(0xFFB5651D)],
    RoomType.cuisine => const [Color(0xFFFFD27A), Color(0xFFFFA22E)],
    RoomType.salleDeBain => const [Color(0xFFF3C9A8), Color(0xFFDE9566)],
    RoomType.autre => const [Color(0xFFC79A7E), Color(0xFF8A5A3C)],
  };
}

/// Image d'une pièce : sa photo, ou un dégradé coloré avec l'émoji de son type.
class RoomCover extends StatelessWidget {
  final Room room;
  final double emojiSize;

  const RoomCover({super.key, required this.room, this.emojiSize = 54});

  @override
  Widget build(BuildContext context) {
    final photo = room.photoUrl;
    if (photo != null && photo.isNotEmpty) return NetImage(photo, fallbackIcon: Icons.chair_outlined);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: room.type.colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -20,
            bottom: -24,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.12)),
            ),
          ),
          Center(
            child: Text(room.type.emoji, style: TextStyle(fontSize: emojiSize)),
          ),
        ],
      ),
    );
  }
}
