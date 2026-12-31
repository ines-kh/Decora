import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/routing/transitions.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_drawer.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/catalog_item.dart';
import '../../viewmodels/catalog_viewmodel.dart';
import '../../viewmodels/seller_viewmodel.dart';
import '../rentals/rental_widgets.dart';
import 'catalog_form_screen.dart';

/// Onglet « Catalogue » du vendeur : meubles à vendre, avec leur stock.
class SellerCatalogScreen extends StatefulWidget {
  const SellerCatalogScreen({super.key});

  @override
  State<SellerCatalogScreen> createState() => _SellerCatalogScreenState();
}

class _SellerCatalogScreenState extends State<SellerCatalogScreen> {
  @override
  void initState() {
    super.initState();
    final vm = context.read<CatalogViewModel>();
    if (!vm.loaded) WidgetsBinding.instance.addPostFrameCallback((_) => vm.load());
  }

  Future<void> _openForm({CatalogItem? item}) async {
    final catalog = context.read<CatalogViewModel>();
    final seller = context.read<SellerCatalogViewModel>();
    await Navigator.of(context).push(
      fadeThroughRoute(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: catalog),
            ChangeNotifierProvider.value(value: seller),
          ],
          child: CatalogFormScreen(item: item),
        ),
      ),
    );
    if (mounted) catalog.load();
  }

  Future<void> _changeStock(CatalogItem item, int delta) async {
    final seller = context.read<SellerCatalogViewModel>();
    final catalog = context.read<CatalogViewModel>();
    final ok = await seller.setStock(item.id, item.stock + delta);
    if (!mounted) return;
    if (ok) {
      await catalog.load();
    } else {
      showAppSnack(context, seller.errorMessage ?? 'Stock non modifié.', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CatalogViewModel>();
    return Scaffold(
      appBar: AppBar(leadingWidth: 64, leading: const AppMenuButton(), title: const Text('Catalogue des meubles')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un meuble'),
      ),
      body: !vm.loaded && vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : !vm.loaded && vm.errorMessage != null
          ? EmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'Catalogue indisponible',
              message: vm.errorMessage!,
              action: FilledButton.icon(
                onPressed: vm.load,
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            )
          : RefreshIndicator(
              onRefresh: vm.load,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                itemCount: vm.items.length,
                itemBuilder: (context, i) {
                  final item = vm.items[i];
                  return _CatalogRow(
                    item: item,
                    onTap: () => _openForm(item: item),
                    onStock: (d) => _changeStock(item, d),
                  ).animate().fadeIn(delay: (40 * (i % 8)).ms);
                },
              ),
            ),
    );
  }
}

class _CatalogRow extends StatelessWidget {
  final CatalogItem item;
  final VoidCallback onTap;
  final ValueChanged<int> onStock;
  const _CatalogRow({required this.item, required this.onTap, required this.onStock});

  @override
  Widget build(BuildContext context) {
    final color = item.inStock ? AppColors.success : AppColors.error;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 92,
          child: Row(
            children: [
              SizedBox(width: 92, height: 92, child: NetImage(item.imageUrl, fallbackIcon: Icons.chair_outlined)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.night),
                      ),
                      Text(
                        '${item.category} · ${dt(item.price)}',
                        style: TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                      Text(
                        item.inStock ? '${item.stock} en stock' : 'Épuisé',
                        style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Ajouter un exemplaire',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => onStock(1),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                  IconButton(
                    tooltip: 'Retirer un exemplaire',
                    visualDensity: VisualDensity.compact,
                    onPressed: item.stock > 0 ? () => onStock(-1) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
