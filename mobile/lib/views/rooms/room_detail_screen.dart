import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/di/locator.dart';
import '../../core/routing/transitions.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/room_cover.dart';
import '../../models/furniture_item.dart';
import '../../models/room.dart';
import '../../repositories/interfaces/auth_repository.dart';
import '../../repositories/interfaces/item_repository.dart';
import '../../repositories/interfaces/room_repository.dart';
import '../../services/cloudinary_service.dart';
import '../../viewmodels/room_detail_viewmodel.dart';
import '../../viewmodels/rooms_viewmodel.dart';
import '../planner/planner_screen.dart';
import 'item_form_screen.dart';
import 'room_form_screen.dart';

final _money = NumberFormat.currency(locale: 'fr_FR', symbol: 'DT', decimalDigits: 0);

class RoomDetailScreen extends StatelessWidget {
  final Room room;
  const RoomDetailScreen({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RoomDetailViewModel(
        roomId: room.id,
        initialRoom: room,
        rooms: locator<RoomRepository>(),
        items: locator<ItemRepository>(),
        auth: locator<AuthRepository>(),
        cloudinary: locator<CloudinaryService>(),
      ),
      child: const _RoomDetailView(),
    );
  }
}

class _RoomDetailView extends StatelessWidget {
  const _RoomDetailView();

  Future<void> _deleteRoom(BuildContext context, Room room) async {
    final ok = await confirmDialog(
      context,
      title: 'Supprimer la pièce ?',
      message: '« ${room.name} » et tous ses meubles seront supprimés définitivement.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final roomsVm = context.read<RoomsViewModel>();
    final done = await roomsVm.deleteRoom(room.id);
    if (!context.mounted) return;
    if (done) {
      showAppSnack(context, 'Pièce supprimée.');
      Navigator.pop(context);
    } else {
      showAppSnack(context, roomsVm.errorMessage!, error: true);
    }
  }

  void _openItemForm(BuildContext context, {FurnitureItem? item}) {
    final vm = context.read<RoomDetailViewModel>();
    Navigator.push(
      context,
      fadeThroughRoute(
        ChangeNotifierProvider.value(
          value: vm,
          child: ItemFormScreen(item: item),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RoomDetailViewModel>();
    final room = vm.room!;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: room.type.colors.first,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                room.name,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  RoomCover(room: room, emojiSize: 72),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, Colors.black54],
                        begin: Alignment.center,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Modifier',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.push(
                  context,
                  fadeThroughRoute(
                    ChangeNotifierProvider.value(
                      value: context.read<RoomsViewModel>(),
                      child: RoomFormScreen(room: room),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Supprimer',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _deleteRoom(context, room),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: _BudgetCard(vm: vm, room: room),
          ),
          SliverToBoxAdapter(
            child: _PlannerBanner(
              placed: vm.items.where((i) => i.isPlaced).length,
              total: vm.items.length,
              onTap: () => Navigator.push(
                context,
                fadeThroughRoute(
                  ChangeNotifierProvider.value(
                    value: vm,
                    child: PlannerScreen(room: room),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _filterChip(context, vm, null, 'Tous (${vm.items.length})'),
                  ...ItemStatus.values.map(
                    (s) => _filterChip(context, vm, s, '${s.label} (${vm.items.where((i) => i.status == s).length})'),
                  ),
                ],
              ),
            ),
          ),
          if (vm.loadingItems)
            SliverList.builder(
              itemCount: 3,
              itemBuilder: (_, _) => const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ShimmerBox(height: 84, radius: 16),
              ),
            )
          else if (vm.visibleItems.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.chair_alt_outlined,
                title: 'Aucun meuble',
                message: 'Ajoute les meubles que tu as ou que tu veux acheter.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              sliver: SliverList.builder(
                itemCount: vm.visibleItems.length,
                itemBuilder: (context, i) {
                  final item = vm.visibleItems[i];
                  return _ItemTile(
                    item: item,
                    onTap: () => _openItemForm(context, item: item),
                  ).animate().fadeIn(delay: (40 * i).ms).slideX(begin: 0.1);
                },
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openItemForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Meuble'),
      ),
    );
  }

  Widget _filterChip(BuildContext context, RoomDetailViewModel vm, ItemStatus? status, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(label: Text(label), selected: vm.filter == status, onSelected: (_) => vm.setFilter(status)),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final RoomDetailViewModel vm;
  final Room room;
  const _BudgetCard({required this.vm, required this.room});

  /// Vert-turquoise tant que tout va bien, orange quand on approche du budget, rouge au-delà.
  Color get _color {
    if (vm.overBudget) return AppColors.error;
    if (vm.budgetUsage >= 0.8) return AppColors.orange;
    return AppColors.secondary;
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    final percent = (vm.budgetUsage * 100).round();
    final remaining = vm.remaining;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.18), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _InfoChip(icon: Icons.palette_outlined, text: room.style),
              _InfoChip(icon: Icons.straighten, text: room.dimensionsLabel),
              _InfoChip(icon: Icons.crop_square_rounded, text: '${room.areaM2.toStringAsFixed(1)} m²'),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Budget engagé', style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5)),
                    Text(
                      _money.format(vm.plannedSpend),
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: color),
                    ),
                    Text(
                      'sur ${_money.format(room.budget)}',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      remaining >= 0 ? 'Il reste' : 'Dépassé de',
                      style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      _money.format(remaining.abs()),
                      style: TextStyle(color: color, fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: vm.budgetUsage.clamp(0, 1)),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) =>
                  LinearProgressIndicator(value: v, minHeight: 12, color: color, backgroundColor: Colors.grey.shade200),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            vm.overBudget ? 'Budget dépassé ($percent %)' : '$percent % du budget utilisé',
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _MiniStat(label: 'Acheté', value: _money.format(vm.boughtSpend), color: AppColors.success),
              _MiniStat(label: 'À acheter', value: _money.format(vm.wishlistSpend), color: AppColors.orange),
              _MiniStat(
                label: 'Possédé',
                value: '${vm.ownedCount} meuble${vm.ownedCount > 1 ? 's' : ''}',
                color: Colors.blueGrey,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.primary),
          const SizedBox(width: 5),
          Text(text, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MiniStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
        child: Column(
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13),
            ),
            const SizedBox(height: 1),
            Text(label, style: TextStyle(color: Colors.grey.shade700, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  final FurnitureItem item;
  final VoidCallback onTap;
  const _ItemTile({required this.item, required this.onTap});

  Color get _statusColor => switch (item.status) {
    ItemStatus.owned => Colors.blueGrey,
    ItemStatus.wishlist => Colors.orange.shade700,
    ItemStatus.bought => AppColors.success,
  };

  @override
  Widget build(BuildContext context) {
    final vm = context.read<RoomDetailViewModel>();
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (_) => confirmDialog(
        context,
        title: 'Supprimer ce meuble ?',
        message: '« ${item.name} » sera supprimé.',
        confirmLabel: 'Supprimer',
        destructive: true,
      ),
      onDismissed: (_) async {
        final ok = await vm.deleteItem(item.id);
        if (context.mounted) {
          showAppSnack(context, ok ? 'Meuble supprimé.' : vm.errorMessage!, error: !ok);
        }
      },
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Hero(
                    tag: 'item-${item.id}',
                    child: NetImage(item.photoUrl, width: 64, height: 64, fallbackIcon: Icons.chair_alt_outlined),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(
                        '${item.category} · ${_money.format(item.price)}',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          item.status.label,
                          style: TextStyle(color: _statusColor, fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                if (item.status != ItemStatus.owned)
                  IconButton(
                    tooltip: item.status == ItemStatus.bought ? 'Marquer à acheter' : 'Marquer acheté',
                    icon: Icon(
                      item.status == ItemStatus.bought ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: item.status == ItemStatus.bought ? AppColors.success : Colors.grey,
                    ),
                    onPressed: () => vm.toggleBought(item),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bandeau qui ouvre la pièce en 3D.
class _PlannerBanner extends StatelessWidget {
  final int placed;
  final int total;
  final VoidCallback onTap;
  const _PlannerBanner({required this.placed, required this.total, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        decoration: BoxDecoration(
          gradient: AppGradients.deep,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(color: AppColors.violet.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 7)),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(Icons.view_in_ar_rounded, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Voir ma pièce en 3D',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                        Text(
                          total == 0
                              ? 'Ajoute des meubles pour les placer'
                              : '$placed / $total meubles placés · rotation à 360°',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Colors.white),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
