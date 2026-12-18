import 'package:flutter/material.dart';

import '../../models/room.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

/// Couleurs de chaque type de pièce (utilisées quand la pièce n'a pas de photo).
extension RoomTypeStyle on RoomType {
  List<Color> get colors => switch (this) {
    RoomType.chambre => const [Color(0xFF6A2CA0), Color(0xFFE2569B)],
    RoomType.salon => const [AppColors.primary, AppColors.orange],
    RoomType.bureau => const [Color(0xFF0E7F9B), Color(0xFF3CC4A8)],
    RoomType.cuisine => const [Color(0xFFE59A00), Color(0xFFFF7A1A)],
    RoomType.salleDeBain => const [Color(0xFF2F6FDB), Color(0xFF3CC4E8)],
    RoomType.autre => const [Color(0xFF4A3F6B), Color(0xFF8E7CC3)],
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
