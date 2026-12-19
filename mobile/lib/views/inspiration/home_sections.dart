import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../inspiration/inspirations.dart';
import 'inspiration_card.dart';
import 'inspirations_screen.dart';

/// Accueil : catégories de pièces et exemples à la une.
class HomeInspirations extends StatelessWidget {
  const HomeInspirations({super.key});

  @override
  Widget build(BuildContext context) {
    // Un exemple par catégorie à la une.
    final featured = [for (final c in InspirationCategory.values) kInspirations.firstWhere((s) => s.category == c)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Title('Catégories', onAll: () => openInspirations(context)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              for (final c in InspirationCategory.values)
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => openInspirations(context, category: c),
                    child: Column(
                      children: [
                        Container(
                          width: 62,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: AppColors.peach, borderRadius: BorderRadius.circular(18)),
                          child: Text(c.emoji, style: const TextStyle(fontSize: 26)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          c.label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, height: 1.15),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        _Title('Inspirations', onAll: () => openInspirations(context)),
        SizedBox(
          height: 170,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
            itemCount: featured.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) => SizedBox(
              width: 170,
              child: InspirationCard(inspiration: featured[i], onTap: () => openInspiration(context, featured[i])),
            ),
          ),
        ),
      ],
    );
  }
}

class _Title extends StatelessWidget {
  final String text;
  final VoidCallback onAll;
  const _Title(this.text, {required this.onAll});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 6, 12, 2),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        TextButton(onPressed: onAll, child: const Text('Voir tout →')),
      ],
    ),
  );
}
