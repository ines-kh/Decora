import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/di/locator.dart';
import '../../core/routing/transitions.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/furniture_item.dart';
import '../../models/room.dart';
import '../../repositories/interfaces/auth_repository.dart';
import '../../repositories/interfaces/item_repository.dart';
import '../../repositories/interfaces/room_repository.dart';
import '../../services/cloudinary_service.dart';
import '../../viewmodels/room_detail_viewmodel.dart';
import '../../viewmodels/rooms_viewmodel.dart';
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
      fadeThroughRoute(ChangeNotifierProvider.value(value: vm, child: ItemFormScreen(item: item))),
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
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(room.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  NetImage(room.photoUrl, fallbackIcon: Icons.chair_outlined),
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
                  fadeThroughRoute(ChangeNotifierProvider.value(
                    value: context.read<RoomsViewModel>(),
                    child: RoomFormScreen(room: room),
                  )),
                ),
              ),
              IconButton(
                tooltip: 'Supprimer',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _deleteRoom(context, room),
              ),
            ],
          ),
          SliverToBoxAdapter(child: _BudgetCard(vm: vm, room: room)),
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _filterChip(context, vm, null, 'Tous (${vm.items.length})'),
                  ...ItemStatus.values.map((s) =>
                      _filterChip(context, vm, s, '${s.label} (${vm.items.where((i) => i.status == s).length})')),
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
      child: FilterChip(
        label: Text(label),
        selected: vm.filter == status,
        onSelected: (_) => vm.setFilter(status),
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final RoomDetailViewModel vm;
  final Room room;
  const _BudgetCard({required this.vm, required this.room});

  @override
  Widget build(BuildContext context) {
    final color = vm.overBudget ? AppColors.error : AppColors.secondary;
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('${room.type.emoji} ${room.type.label} · ${room.style}',
                    style: TextStyle(color: Colors.grey.shade700)),
                const Spacer(),
                Text('${room.areaM2.toStringAsFixed(1)} m²', style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(_money.format(vm.plannedSpend),
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
                Text(' / ${_money.format(room.budget)}', style: TextStyle(color: Colors.grey.shade600)),
                const Spacer(),
                if (vm.overBudget)
                  const Chip(
                    label: Text('Budget dépassé', style: TextStyle(color: Colors.white, fontSize: 11)),
                    backgroundColor: AppColors.error,
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: vm.budgetUsage.clamp(0, 1)),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 10,
                  color: color,
                  backgroundColor: Colors.grey.shade200,
                ),
              ),
            ),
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
                      Text('${item.category} · ${_money.format(item.price)}',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(item.status.label,
                            style: TextStyle(color: _statusColor, fontSize: 11, fontWeight: FontWeight.w600)),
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
