import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/catalog_item.dart';
import '../../viewmodels/catalog_viewmodel.dart';
import '../../viewmodels/rooms_viewmodel.dart';
import '../catalog/catalog_detail_screen.dart';

final _price = NumberFormat.currency(locale: 'fr_FR', symbol: 'DT', decimalDigits: 0);

/// Étiquettes affichées tour à tour sur les meubles mis en avant.
const _badges = ['Nouveau', 'Coup de cœur', 'Tendance'];

/// Choisit les meubles à mettre en avant : ceux qui ont une photo, avec une rotation chaque jour.
List<CatalogItem> pickFeatured(List<CatalogItem> items, {DateTime? now, int count = 6}) {
  final withPhoto = items.where((i) => (i.imageUrl ?? '').isNotEmpty).toList();
  if (withPhoto.isEmpty) return const [];
  final day = (now ?? DateTime.now()).difference(DateTime(2026)).inDays;
  final start = day % withPhoto.length;
  final total = count < withPhoto.length ? count : withPhoto.length;
  return [for (var i = 0; i < total; i++) withPhoto[(start + i) % withPhoto.length]];
}

/// Carrousel « Meubles du moment » en haut de l'accueil (paquet carousel_slider).
class FeaturedCarousel extends StatefulWidget {
  const FeaturedCarousel({super.key});

  @override
  State<FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<FeaturedCarousel> {
  int _current = 0;

  @override
  void initState() {
    super.initState();
    final vm = _catalog(context);
    if (vm != null && !vm.loaded) {
      WidgetsBinding.instance.addPostFrameCallback((_) => vm.load());
    }
  }

  /// Le catalogue peut ne pas être fourni (ex. écran testé seul) : on n'affiche alors rien.
  CatalogViewModel? _catalog(BuildContext context) {
    try {
      return Provider.of<CatalogViewModel>(context, listen: false);
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = _catalog(context);
    if (vm == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final items = pickFeatured(vm.items);
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text('Meubles du moment', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ),
            CarouselSlider.builder(
              itemCount: items.length,
              options: CarouselOptions(
                height: 190,
                viewportFraction: 0.82,
                enlargeCenterPage: true,
                autoPlay: true,
                autoPlayInterval: const Duration(seconds: 4),
                onPageChanged: (i, _) => setState(() => _current = i),
              ),
              itemBuilder: (context, i, _) => _FeaturedCard(item: items[i], badge: _badges[i % _badges.length]),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < items.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _current ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == _current ? AppColors.primary : AppColors.hairline,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        );
      },
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final CatalogItem item;
  final String badge;
  const _FeaturedCard({required this.item, required this.badge});

  void _open(BuildContext context) {
    final catalog = context.read<CatalogViewModel>();
    final rooms = context.read<RoomsViewModel>();
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: catalog),
            ChangeNotifierProvider.value(value: rooms),
          ],
          child: CatalogDetailScreen(item: item),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: ValueKey('featured-${item.id}'),
      onTap: () => _open(context),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(color: AppColors.brown.withValues(alpha: 0.18), blurRadius: 14, offset: const Offset(0, 6)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            fit: StackFit.expand,
            children: [
              NetImage(item.imageUrl, fallbackIcon: Icons.chair_outlined),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.center,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC000000)],
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    badge,
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              if (item.model3dUrl != null)
                const Positioned(
                  top: 12,
                  right: 12,
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.view_in_ar, size: 16),
                  ),
                ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 12,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _price.format(item.price),
                      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
