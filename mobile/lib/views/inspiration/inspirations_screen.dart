import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routing/transitions.dart';
import '../../core/widgets/common_widgets.dart';
import '../../inspiration/inspirations.dart';
import '../../viewmodels/favorites_viewmodel.dart';
import 'inspiration_card.dart';
import 'inspiration_detail_screen.dart';

/// Ouvre un exemple en gardant accès aux favoris.
void openInspiration(BuildContext context, Inspiration s) =>
    _push(context, context.read<FavoritesViewModel?>(), InspirationDetailScreen(inspiration: s));

/// Ouvre la galerie, éventuellement filtrée sur une catégorie.
void openInspirations(BuildContext context, {InspirationCategory? category}) =>
    _push(context, context.read<FavoritesViewModel?>(), InspirationsScreen(initial: category));

void _push(BuildContext context, FavoritesViewModel? favorites, Widget page) => Navigator.push(
  context,
  fadeThroughRoute(ChangeNotifierProvider<FavoritesViewModel?>.value(value: favorites, child: page)),
);

/// Galerie d'exemples d'aménagement, filtrable par pièce ou par favoris.
class InspirationsScreen extends StatefulWidget {
  final InspirationCategory? initial;
  const InspirationsScreen({super.key, this.initial});

  @override
  State<InspirationsScreen> createState() => _InspirationsScreenState();
}

class _InspirationsScreenState extends State<InspirationsScreen> {
  late InspirationCategory? _category = widget.initial;
  bool _favoritesOnly = false;

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesViewModel?>();
    final list = kInspirations.where((s) {
      if (_favoritesOnly) return favorites?.isFavorite(FavoritesViewModel.inspirationKey(s.id)) ?? false;
      return _category == null || s.category == _category;
    }).toList();

    Widget chip(String label, bool selected, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(label: Text(label), selected: selected, onSelected: (_) => setState(onTap)),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Inspirations')),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                chip('Tous', !_favoritesOnly && _category == null, () {
                  _category = null;
                  _favoritesOnly = false;
                }),
                chip('❤️ Favoris', _favoritesOnly, () => _favoritesOnly = true),
                for (final c in InspirationCategory.values)
                  chip(c.label, !_favoritesOnly && _category == c, () {
                    _category = c;
                    _favoritesOnly = false;
                  }),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const EmptyState(
                    icon: Icons.favorite_border,
                    title: 'Aucun favori',
                    message: 'Touche le cœur d\'un exemple pour le retrouver ici.',
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.82,
                    ),
                    itemCount: list.length,
                    itemBuilder: (context, i) =>
                        InspirationCard(inspiration: list[i], onTap: () => openInspiration(context, list[i])),
                  ),
          ),
        ],
      ),
    );
  }
}
