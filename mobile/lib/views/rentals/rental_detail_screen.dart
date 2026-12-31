import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/rental_item.dart';
import '../../models/reservation.dart';
import '../../viewmodels/rental_viewmodel.dart';
import 'rental_widgets.dart';

/// Fiche d'un décor : choix du nombre d'exemplaires, de la date et de la durée, puis réservation.
class RentalDetailScreen extends StatefulWidget {
  final String rentalId;
  const RentalDetailScreen({super.key, required this.rentalId});

  @override
  State<RentalDetailScreen> createState() => _RentalDetailScreenState();
}

class _RentalDetailScreenState extends State<RentalDetailScreen> {
  int _quantity = 1;
  int _days = 1;
  DateTime _start = DateTime.now().add(const Duration(days: 1));

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
      helpText: 'Début de la location',
    );
    if (picked != null) setState(() => _start = picked);
  }

  Future<void> _reserve(RentalItem rental) async {
    final vm = context.read<RentalViewModel>();
    final total = Reservation.computeTotal(pricePerDay: rental.pricePerDay, quantity: _quantity, days: _days);
    final ok = await confirmDialog(
      context,
      title: 'Confirmer la réservation ?',
      message:
          '$_quantity × ${rental.name} pendant $_days jour${_days > 1 ? 's' : ''}, à partir du ${shortDate(context, _start)}.\nTotal : ${dt(total)} (à régler chez le vendeur).',
      confirmLabel: 'Réserver',
    );
    if (!ok || !mounted) return;
    final done = await vm.reserve(rental, quantity: _quantity, days: _days, start: _start);
    if (!mounted) return;
    if (done) {
      showAppSnack(context, 'Réservation enregistrée ! Retrouve-la dans « Mes réservations ».');
      Navigator.of(context).pop();
    } else {
      showAppSnack(context, vm.errorMessage ?? 'Réservation impossible.', error: true);
    }
  }

  bool _modelFailed = false;

  /// Modèle 3D à faire tourner du doigt ; la photo sert de repli (pas de modèle ou hors connexion).
  Widget _viewer(RentalItem rental) {
    final url = rental.model3dUrl;
    if (url == null || url.isEmpty || _modelFailed) {
      return NetImage(rental.imageUrl, fallbackIcon: Icons.celebration_outlined);
    }
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.soft, AppColors.peach],
        ),
      ),
      child: Flutter3DViewer(
        src: url,
        progressBarColor: AppColors.primary,
        onError: (_) {
          if (mounted) setState(() => _modelFailed = true);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RentalViewModel>();
    final rental = vm.byId(widget.rentalId);
    if (rental == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.search_off,
          title: 'Décor introuvable',
          message: 'Le vendeur l\'a peut-être retiré.',
        ),
      );
    }
    final maxQty = rental.availableStock < 1 ? 1 : rental.availableStock;
    if (_quantity > maxQty) _quantity = maxQty;
    final total = Reservation.computeTotal(pricePerDay: rental.pricePerDay, quantity: _quantity, days: _days);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(rental.name)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          SizedBox(height: 260, child: _viewer(rental)),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(rental.name, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    StockBadge(rental: rental),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${rental.party.emoji} ${rental.party.label} · proposé par ${rental.sellerName}',
                  style: TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 10),
                Text(
                  '${dt(rental.pricePerDay)} / jour',
                  style: text.titleLarge?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w800),
                ),
                if (rental.description.isNotEmpty) ...[const SizedBox(height: 12), Text(rental.description)],
                const SizedBox(height: 22),
                Text('Ma réservation', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                _Stepper(
                  icon: Icons.inventory_2_outlined,
                  label: 'Exemplaires',
                  value: _quantity,
                  min: 1,
                  max: maxQty,
                  onChanged: (v) => setState(() => _quantity = v),
                ),
                _Stepper(
                  icon: Icons.timer_outlined,
                  label: 'Jours',
                  value: _days,
                  min: 1,
                  max: RentalItem.maxDays,
                  onChanged: (v) => setState(() => _days = v),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_outlined, color: AppColors.primary),
                  title: const Text('Début de la location'),
                  subtitle: Text(shortDate(context, _start)),
                  trailing: TextButton(onPressed: _pickDate, child: const Text('Changer')),
                ),
                const Divider(),
                Row(
                  children: [
                    const Text('Total'),
                    const Spacer(),
                    Text(
                      dt(total),
                      style: text.titleLarge?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Le paiement se fait directement chez le vendeur.',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: rental.isAvailable ? 'Réserver' : 'Tout est réservé',
                  icon: Icons.event_available,
                  loading: vm.isLoading,
                  onPressed: rental.isAvailable ? () => _reserve(rental) : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _Stepper({
    required this.icon,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Moins',
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          SizedBox(
            width: 28,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ),
          IconButton(
            tooltip: 'Plus',
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}
