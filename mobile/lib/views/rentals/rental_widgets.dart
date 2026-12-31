import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/rental_item.dart';
import '../../models/reservation.dart';

final _money = NumberFormat.decimalPattern('fr_FR');

String dt(num value) => '${_money.format(value)} DT';

String shortDate(BuildContext context, DateTime date) => MaterialLocalizations.of(context).formatMediumDate(date);

/// Pastilles de choix du type de fête (Mariage, Fiançailles, Anniversaire…).
class PartyChips extends StatelessWidget {
  final PartyType? selected;
  final ValueChanged<PartyType?> onSelected;
  final bool withAll;

  const PartyChips({super.key, required this.selected, required this.onSelected, this.withAll = true});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          if (withAll)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: const Text('Tous'),
                selected: selected == null,
                onSelected: (_) => onSelected(null),
              ),
            ),
          for (final p in PartyType.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text('${p.emoji} ${p.label}'),
                selected: selected == p,
                onSelected: (_) => onSelected(p),
              ),
            ),
        ],
      ),
    );
  }
}

/// Carte d'un décor : photo, prix par jour et stock.
class RentalCard extends StatelessWidget {
  final RentalItem rental;
  final VoidCallback onTap;
  final Widget? trailing;
  final double height;

  /// Si renseigné, toucher la photo ouvre le modèle 3D.
  final VoidCallback? onView3D;

  const RentalCard({
    super.key,
    required this.rental,
    required this.onTap,
    this.trailing,
    this.height = 112,
    this.onView3D,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              SizedBox(
                width: 112,
                height: height,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NetImage(rental.imageUrl, fallbackIcon: Icons.celebration_outlined),
                    if (onView3D != null && (rental.model3dUrl ?? '').isNotEmpty)
                      Positioned(
                        left: 6,
                        bottom: 6,
                        child: Material(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: onView3D,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.view_in_ar, size: 14, color: Colors.white),
                                  Text(
                                    ' Voir en 3D',
                                    style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        rental.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.night),
                      ),
                      Text(
                        '${rental.party.emoji} ${rental.party.label}',
                        style: TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                      Text(
                        '${dt(rental.pricePerDay)} / jour',
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
                      ),
                      Row(
                        children: [
                          StockBadge(rental: rental),
                          if (rental.model3dUrl != null) ...[
                            const SizedBox(width: 6),
                            const Icon(Icons.view_in_ar, size: 16, color: AppColors.primary),
                            const Text(
                              ' 3D',
                              style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// « 3 disponibles » en vert, « Tout est réservé » en rouge.
class StockBadge extends StatelessWidget {
  final RentalItem rental;
  const StockBadge({super.key, required this.rental});

  @override
  Widget build(BuildContext context) {
    final color = rental.isAvailable ? AppColors.success : AppColors.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
      child: Text(
        rental.stockLabel,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

Color statusColor(ReservationStatus s) => switch (s) {
  ReservationStatus.active => AppColors.primary,
  ReservationStatus.cancelled => AppColors.error,
  ReservationStatus.returned => AppColors.success,
};

/// Ligne d'une réservation (vue client ou vendeur).
class ReservationTile extends StatelessWidget {
  final Reservation reservation;

  /// Vue vendeur : on affiche le nom du client ; sinon rien de plus.
  final bool showClient;
  final String? actionLabel;
  final VoidCallback? onAction;

  const ReservationTile({
    super.key,
    required this.reservation,
    this.showClient = false,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    final color = statusColor(r.status);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: NetImage(r.rentalImageUrl, fallbackIcon: Icons.celebration_outlined),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${r.quantity} × ${r.rentalName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.night),
                      ),
                      if (showClient)
                        Text('Client : ${r.clientName}', style: TextStyle(color: AppColors.muted, fontSize: 12)),
                      Text(
                        'Du ${shortDate(context, r.startDate)} au ${shortDate(context, r.endDate)}',
                        style: TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    r.status.label,
                    style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '${r.days} jour${r.days > 1 ? 's' : ''} · ${dt(r.total)}',
                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                if (r.isActive && onAction != null)
                  TextButton(onPressed: onAction, child: Text(actionLabel ?? 'Annuler')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
