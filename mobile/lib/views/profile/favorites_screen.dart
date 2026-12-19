import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/di/locator.dart';
import '../../core/errors/app_exception.dart';
import '../../core/routing/transitions.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../inspiration/inspirations.dart';
import '../../models/catalog_item.dart';
import '../../repositories/interfaces/catalog_repository.dart';
import '../../viewmodels/catalog_viewmodel.dart';
import '../../viewmodels/favorites_viewmodel.dart';
import '../../viewmodels/rooms_viewmodel.dart';
import '../catalog/catalog_detail_screen.dart';
import '../inspiration/favorite_button.dart';
import '../inspiration/inspiration_card.dart';
import '../inspiration/inspirations_screen.dart';

enum _Filter { tous, meubles, inspirations }

/// « Mes favoris » : les meubles et les exemples marqués d'un cœur.
class FavoritesScreen extends StatefulWidget {
  /// Appelé par « Découvrir le catalogue » quand il n'y a encore aucun favori.
  final VoidCallback? onDiscover;

  /// Chargement du catalogue (remplaçable dans les tests).
  final Future<List<CatalogItem>> Function()? loadItems;
  const FavoritesScreen({super.key, this.onDiscover, this.loadItems});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  _Filter _filter = _Filter.tous;
  String _query = '';
  List<CatalogItem> _catalog = const [];
  String? _catalogError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await (widget.loadItems ?? () => locator<CatalogRepository>().items())();
      if (mounted) setState(() => _catalog = items);
    } catch (e) {
      if (mounted) setState(() => _catalogError = AppException.from(e).message);
    }
  }

  void _openItem(CatalogItem item) => Navigator.push(
    context,
    fadeThroughRoute(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: context.read<CatalogViewModel>()),
          ChangeNotifierProvider.value(value: context.read<RoomsViewModel>()),
        ],
        child: CatalogDetailScreen(item: item),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesViewModel?>();
    bool liked(String key) => favorites?.isFavorite(key) ?? false;
    bool matches(String name) => name.toLowerCase().contains(_query.trim().toLowerCase());

    final items = _filter == _Filter.inspirations
        ? const <CatalogItem>[]
        : _catalog.where((i) => liked(FavoritesViewModel.catalogKey(i.id)) && matches(i.name)).toList();
    final ideas = _filter == _Filter.meubles
        ? const <Inspiration>[]
        : kInspirations.where((s) => liked(FavoritesViewModel.inspirationKey(s.id)) && matches(s.title)).toList();

    Widget chip(String label, _Filter value) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _filter == value,
        onSelected: (_) => setState(() => _filter = value),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Mes favoris')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Rechercher dans vos favoris…',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                chip('Tous', _Filter.tous),
                chip('Meubles', _Filter.meubles),
                chip('Inspirations', _Filter.inspirations),
              ],
            ),
          ),
          if (_catalogError != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text('Meubles indisponibles : $_catalogError', style: const TextStyle(color: AppColors.error)),
            ),
          Expanded(
            child: items.isEmpty && ideas.isEmpty
                ? EmptyState(
                    icon: Icons.favorite_rounded,
                    title: 'Aucun favori pour le moment',
                    message: 'Ajoutez des meubles ou des idées à vos favoris pour les retrouver ici.',
                    action: widget.onDiscover == null
                        ? null
                        : FilledButton(onPressed: widget.onDiscover, child: const Text('Découvrir le catalogue →')),
                  )
                : GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.8,
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                    children: [
                      for (final item in items)
                        _ItemCard(key: ValueKey('m${item.id}'), item: item, onTap: () => _openItem(item)),
                      for (final s in ideas)
                        InspirationCard(key: ValueKey(s.id), inspiration: s, onTap: () => openInspiration(context, s)),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  final CatalogItem item;
  final VoidCallback onTap;
  const _ItemCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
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
                NetImage(item.imageUrl, fallbackIcon: Icons.chair_outlined),
                Positioned(
                  top: 8,
                  right: 8,
                  child: FavoriteButton(favoriteKey: FavoritesViewModel.catalogKey(item.id)),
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
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                ),
                Text(
                  '${NumberFormat.decimalPattern('fr_FR').format(item.price)} DT',
                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
