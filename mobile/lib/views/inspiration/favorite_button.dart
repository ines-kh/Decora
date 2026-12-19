import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../viewmodels/favorites_viewmodel.dart';

/// Cœur rond posé sur une carte. Invisible si les favoris ne sont pas disponibles.
class FavoriteButton extends StatelessWidget {
  final String favoriteKey;
  const FavoriteButton({super.key, required this.favoriteKey});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FavoritesViewModel?>();
    if (vm == null) return const SizedBox.shrink();
    final on = vm.isFavorite(favoriteKey);
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      elevation: 1,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () async {
          final ok = await vm.toggle(favoriteKey);
          if (!ok && context.mounted) showAppSnack(context, vm.errorMessage ?? 'Favori non enregistré.', error: true);
        },
        child: Tooltip(
          message: on ? 'Retirer des favoris' : 'Ajouter aux favoris',
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(
              on ? Icons.favorite : Icons.favorite_border,
              size: 18,
              color: on ? AppColors.primary : AppColors.night,
            ),
          ),
        ),
      ),
    );
  }
}
