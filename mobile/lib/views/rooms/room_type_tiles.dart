import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/room.dart';

/// Choix du type de pièce sous forme de tuiles.
class RoomTypeTiles extends StatelessWidget {
  final RoomType selected;
  final ValueChanged<RoomType> onChanged;
  const RoomTypeTiles({super.key, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = (box.maxWidth - 20) / 3;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final t in RoomType.values)
            SizedBox(
              width: width,
              child: Material(
                color: t == selected ? AppColors.primary : AppColors.peach,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => onChanged(t),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(
                      children: [
                        Text(t.emoji, style: const TextStyle(fontSize: 22)),
                        Text(
                          t.label,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t == selected ? Colors.white : AppColors.night,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
