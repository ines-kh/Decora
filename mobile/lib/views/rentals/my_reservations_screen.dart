import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common_widgets.dart';
import '../../viewmodels/rental_viewmodel.dart';
import 'rental_widgets.dart';

/// Liste des réservations du client, avec annulation.
class MyReservationsScreen extends StatelessWidget {
  const MyReservationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RentalViewModel>();
    final list = vm.reservations;
    return Scaffold(
      appBar: AppBar(title: const Text('Mes réservations')),
      body: list.isEmpty
          ? const EmptyState(
              icon: Icons.event_busy_outlined,
              title: 'Aucune réservation',
              message: 'Réserve un décor dans l\'onglet Fêtes : il apparaîtra ici.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (context, i) => ReservationTile(
                reservation: list[i],
                actionLabel: 'Annuler',
                onAction: () async {
                  final ok = await confirmDialog(
                    context,
                    title: 'Annuler la réservation ?',
                    message: 'Les exemplaires seront remis à disposition des autres clients.',
                    confirmLabel: 'Annuler la réservation',
                    destructive: true,
                  );
                  if (!ok || !context.mounted) return;
                  final done = await vm.cancel(list[i]);
                  if (!context.mounted) return;
                  showAppSnack(
                    context,
                    done ? 'Réservation annulée.' : (vm.errorMessage ?? 'Annulation impossible.'),
                    error: !done,
                  );
                },
              ),
            ),
    );
  }
}
