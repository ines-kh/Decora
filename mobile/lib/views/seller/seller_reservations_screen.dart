import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../../core/widgets/app_drawer.dart';
import '../../core/widgets/common_widgets.dart';
import '../../viewmodels/seller_viewmodel.dart';
import '../rentals/rental_widgets.dart';

/// Réservations reçues par le vendeur : il confirme le retour du matériel pour le remettre en stock.
class SellerReservationsScreen extends StatelessWidget {
  const SellerReservationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SellerViewModel>();
    final list = vm.reservations;
    return Scaffold(
      appBar: AppBar(leadingWidth: 64, leading: const AppMenuButton(), title: const Text('Réservations reçues')),
      body: list.isEmpty
          ? const EmptyState(
              icon: Icons.event_note_outlined,
              title: 'Aucune réservation',
              message: 'Quand un client réserve un de tes décors, il apparaît ici.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (context, i) => ReservationTile(
                reservation: list[i],
                showClient: true,
                actionLabel: 'Matériel rendu',
                onAction: () async {
                  final ok = await confirmDialog(
                    context,
                    title: 'Matériel rendu ?',
                    message: 'Les exemplaires reviendront dans ton stock disponible.',
                    confirmLabel: 'Oui, rendu',
                  );
                  if (!ok || !context.mounted) return;
                  final done = await vm.markReturned(list[i]);
                  if (!context.mounted) return;
                  showAppSnack(
                    context,
                    done ? 'Stock mis à jour.' : (vm.errorMessage ?? 'Action impossible.'),
                    error: !done,
                  );
                },
              ),
            ),
    );
  }
}
