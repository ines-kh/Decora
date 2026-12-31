import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/routing/transitions.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_drawer.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/rental_demo.dart';
import '../../models/rental_item.dart';
import '../../viewmodels/seller_viewmodel.dart';
import '../rentals/rental_3d_screen.dart';
import '../rentals/rental_widgets.dart';
import 'rental_form_screen.dart';

/// Onglet « Stock » du vendeur : ses décors à louer, avec le stock modifiable.
class SellerStockScreen extends StatelessWidget {
  const SellerStockScreen({super.key});

  void _openForm(BuildContext context, SellerViewModel vm, {RentalItem? rental}) {
    Navigator.of(context).push(
      fadeThroughRoute(
        ChangeNotifierProvider.value(
          value: vm,
          child: RentalFormScreen(rental: rental),
        ),
      ),
    );
  }

  Future<void> _addDemo(BuildContext context, SellerViewModel vm) async {
    final ok = await confirmDialog(
      context,
      title: 'Ajouter les décors de démo ?',
      message:
          '${kDemoRentals.length} décors (mariage, fiançailles, anniversaire, autre fête) avec photo et modèle 3D. Ceux que tu as déjà ne sont pas dupliqués.',
      confirmLabel: 'Ajouter',
    );
    if (!ok || !context.mounted) return;
    final done = await vm.addDemoRentals();
    if (!context.mounted) return;
    showAppSnack(
      context,
      done ? 'Décors de démonstration ajoutés.' : (vm.errorMessage ?? 'Ajout impossible.'),
      error: !done,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SellerViewModel>();
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: const AppMenuButton(),
        title: const Text('Mes décors à louer'),
        actions: [
          IconButton(
            tooltip: 'Ajouter les décors de démonstration',
            onPressed: () => _addDemo(context, vm),
            icon: const Icon(Icons.playlist_add),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context, vm),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un décor'),
      ),
      body: !vm.loaded
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Row(
                    children: [
                      _Kpi(icon: Icons.celebration_outlined, value: '${vm.rentals.length}', label: 'Décors'),
                      const SizedBox(width: 10),
                      _Kpi(icon: Icons.outbox_outlined, value: '${vm.itemsOut}', label: 'Sortis'),
                      const SizedBox(width: 10),
                      _Kpi(
                        icon: Icons.event_available_outlined,
                        value: '${vm.activeReservations.length}',
                        label: 'Réservations',
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: vm.rentals.isEmpty
                      ? EmptyState(
                          icon: Icons.inventory_2_outlined,
                          title: 'Aucun décor',
                          message: 'Ajoute ton premier décor de fête, ou remplis ton stock avec les décors de démonstration.',
                          action: FilledButton.icon(
                            onPressed: () => _addDemo(context, vm),
                            icon: const Icon(Icons.playlist_add),
                            label: const Text('Ajouter 18 décors de démo'),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                          itemCount: vm.rentals.length,
                          itemBuilder: (context, i) {
                            final r = vm.rentals[i];
                            return RentalCard(
                              rental: r,
                              height: 132,
                              onView3D: () => Navigator.push(
                                context,
                                MaterialPageRoute<void>(builder: (_) => Rental3DScreen(rental: r)),
                              ),
                              onTap: () => _openForm(context, vm, rental: r),
                              trailing: _StockControl(rental: r, vm: vm),
                            ).animate().fadeIn(delay: (50 * (i % 6)).ms);
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class _Kpi extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _Kpi({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.night),
          ),
          Text(label, style: TextStyle(color: AppColors.muted, fontSize: 12)),
        ],
      ),
    ),
  );
}

/// Boutons + / − du stock total, avec le nombre d'exemplaires possédés.
class _StockControl extends StatelessWidget {
  final RentalItem rental;
  final SellerViewModel vm;
  const _StockControl({required this.rental, required this.vm});

  Future<void> _change(BuildContext context, int delta) async {
    final ok = await vm.changeStock(rental, delta);
    if (!ok && context.mounted) showAppSnack(context, vm.errorMessage ?? 'Stock non modifié.', error: true);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            tooltip: 'Ajouter un exemplaire',
            iconSize: 22,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 34, height: 34),
            onPressed: () => _change(context, 1),
            icon: const Icon(Icons.add_circle_outline),
          ),
          Text('${rental.totalStock}', style: const TextStyle(fontWeight: FontWeight.w800)),
          Text('en stock', style: TextStyle(color: AppColors.muted, fontSize: 10)),
          IconButton(
            tooltip: 'Retirer un exemplaire',
            iconSize: 22,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 34, height: 34),
            onPressed: () => _change(context, -1),
            icon: const Icon(Icons.remove_circle_outline),
          ),
        ],
      ),
    );
  }
}
