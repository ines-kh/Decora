import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_drawer.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/catalog_item.dart';
import '../../viewmodels/catalog_viewmodel.dart';
import '../../viewmodels/favorites_viewmodel.dart';
import '../inspiration/favorite_button.dart';
import '../../viewmodels/rooms_viewmodel.dart';
import 'catalog_detail_screen.dart';

final _money = NumberFormat.decimalPattern('fr_FR');

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _search = TextEditingController();
  bool _favoritesOnly = false;

  @override
  void initState() {
    super.initState();
    final vm = context.read<CatalogViewModel>();
    if (!vm.loaded) WidgetsBinding.instance.addPostFrameCallback((_) => vm.load());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CatalogViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Catalogue 3D'), leading: const AppMenuButton(), leadingWidth: 64),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onSubmitted: vm.search,
              decoration: InputDecoration(
                hintText: 'Rechercher un meuble…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _search.clear();
                          vm.search('');
                          setState(() {});
                        },
                      ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _chip('Tous', !_favoritesOnly && vm.selectedCategory == null, () => _select(vm, null)),
                _chip('❤️ Favoris', _favoritesOnly, () {
                  setState(() => _favoritesOnly = true);
                  vm.selectCategory(null);
                }),
                ...vm.categories.map(
                  (c) => _chip(c.name, !_favoritesOnly && vm.selectedCategory == c.id, () => _select(vm, c.id)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _content(vm)),
        ],
      ),
    );
  }

  void _select(CatalogViewModel vm, int? category) {
    setState(() => _favoritesOnly = false);
    vm.selectCategory(category);
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(label: Text(label), selected: selected, onSelected: (_) => onTap()),
  );

  Widget _content(CatalogViewModel vm) {
    if (!vm.loaded && vm.isLoading) {
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: _grid,
        itemCount: 6,
        itemBuilder: (_, _) => const ShimmerBox(height: 200, radius: 18),
      );
    }
    if (!vm.loaded && vm.errorMessage != null) {
      return EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Catalogue indisponible',
        message: vm.errorMessage!,
        action: FilledButton.icon(onPressed: vm.load, icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
      );
    }
    final favorites = context.watch<FavoritesViewModel?>();
    final items = _favoritesOnly
        ? vm.items.where((i) => favorites?.isFavorite(FavoritesViewModel.catalogKey(i.id)) ?? false).toList()
        : vm.items;
    if (_favoritesOnly && items.isEmpty) {
      return const EmptyState(
        icon: Icons.favorite_border,
        title: 'Aucun favori',
        message: 'Touche le cœur d\'un meuble pour le retrouver ici.',
      );
    }
    if (items.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off,
        title: 'Aucun meuble trouvé',
        message: 'Essaie une autre recherche ou une autre catégorie.',
      );
    }
    return RefreshIndicator(
      onRefresh: vm.load,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        gridDelegate: _grid,
        itemCount: items.length,
        itemBuilder: (context, i) => _ItemCard(
          key: ValueKey(items[i].id),
          item: items[i],
        ).animate().fadeIn(delay: (60 * (i % 6)).ms).scale(begin: const Offset(0.95, 0.95)),
      ),
    );
  }

  static const _grid = SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    mainAxisSpacing: 12,
    crossAxisSpacing: 12,
    childAspectRatio: 0.78,
  );
}

class _ItemCard extends StatelessWidget {
  final CatalogItem item;
  const _ItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final vm = context.read<CatalogViewModel>();
    final rooms = context.read<RoomsViewModel>();
    return OpenContainer(
      transitionDuration: const Duration(milliseconds: 500),
      closedElevation: 1,
      closedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      closedColor: AppColors.surface,
      openColor: AppColors.background,
      openBuilder: (_, _) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: vm),
          ChangeNotifierProvider.value(value: rooms),
        ],
        child: CatalogDetailScreen(item: item),
      ),
      closedBuilder: (_, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                NetImage(item.imageUrl, fallbackIcon: Icons.chair_outlined),
                Positioned(top: 8, left: 8, child: FavoriteButton(favoriteKey: FavoritesViewModel.catalogKey(item.id))),
                if (item.model3dUrl != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.view_in_ar, size: 14, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            '3D',
                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.night),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_money.format(item.price)} DT',
                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
