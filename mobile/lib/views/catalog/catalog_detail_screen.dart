import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/catalog_item.dart';
import '../../models/purchase_check.dart';
import '../../models/room.dart';
import '../../viewmodels/catalog_viewmodel.dart';
import '../../viewmodels/rooms_viewmodel.dart';

final _money = NumberFormat.decimalPattern('fr_FR');

/// Fiche d'un meuble : modèle 3D à faire tourner, détails et ajout à une pièce.
class CatalogDetailScreen extends StatefulWidget {
  final CatalogItem item;
  const CatalogDetailScreen({super.key, required this.item});

  @override
  State<CatalogDetailScreen> createState() => _CatalogDetailScreenState();
}

class _CatalogDetailScreenState extends State<CatalogDetailScreen> {
  final _controller = Flutter3DController();
  bool _modelLoaded = false;
  bool _modelFailed = false;
  bool _rotating = false;

  CatalogItem get item => widget.item;

  void _toggleRotation() {
    setState(() => _rotating = !_rotating);
    if (_rotating) {
      _controller.startRotation(rotationSpeed: 30);
    } else {
      _controller.stopRotation();
    }
  }

  Future<void> _addToRoom() async {
    final rooms = context.read<RoomsViewModel>().rooms;
    if (rooms.isEmpty) {
      showAppSnack(context, 'Crée d\'abord une pièce dans l\'onglet Pièces.', error: true);
      return;
    }
    // Pour chaque pièce : le budget permet-il cet achat, et le meuble tient-il dans l'espace ?
    final catalog = context.read<CatalogViewModel>();
    final checks = await Future.wait(rooms.map((r) => catalog.checkPurchase(item, r)));
    if (!mounted) return;
    final room = await showModalBottomSheet<Room>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                child: Text('Puis-je l\'ajouter ? Choisis la pièce', style: Theme.of(ctx).textTheme.titleMedium),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  '${item.name} · ${_money.format(item.price)} DT · ${item.dimensionsLabel}',
                  style: TextStyle(fontSize: 12.5, color: AppColors.muted),
                ),
              ),
              for (var i = 0; i < rooms.length; i++) _RoomChoice(room: rooms[i], check: checks[i]),
            ],
          ),
        ),
      ),
    );
    if (room == null || !mounted) return;

    final vm = catalog;
    final ok = await vm.addToRoom(item, room);
    if (!mounted) return;
    showAppSnack(
      context,
      ok ? '« ${item.name} » ajouté à ${room.name} (À acheter).' : vm.errorMessage ?? 'Ajout impossible.',
      error: !ok,
    );
  }

  @override
  Widget build(BuildContext context) {
    final adding = context.select<CatalogViewModel, bool>((vm) => vm.isLoading);
    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: ListView(
        children: [
          SizedBox(height: 340, child: _viewer()),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      '${_money.format(item.price)} DT',
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Chip(avatar: const Icon(Icons.category_outlined, size: 18), label: Text(item.category)),
                    if (item.style.isNotEmpty)
                      Chip(avatar: const Icon(Icons.palette_outlined, size: 18), label: Text(item.style)),
                    Chip(avatar: const Icon(Icons.straighten, size: 18), label: Text(item.dimensionsLabel)),
                    Chip(
                      avatar: Icon(
                        item.inStock ? Icons.inventory_2_outlined : Icons.block,
                        size: 18,
                        color: item.inStock ? AppColors.success : AppColors.error,
                      ),
                      label: Text(item.inStock ? '${item.stock} en stock' : 'Épuisé'),
                    ),
                  ],
                ),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(item.description, style: const TextStyle(height: 1.45)),
                ],
                const SizedBox(height: 24),
                PrimaryButton(
                  label: item.inStock ? 'Ajouter à une pièce' : 'Épuisé chez le vendeur',
                  icon: Icons.add_home_outlined,
                  loading: adding,
                  onPressed: item.inStock ? _addToRoom : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _viewer() {
    final url = item.model3dUrl;
    if (url == null || url.isEmpty || _modelFailed) {
      return Stack(
        fit: StackFit.expand,
        children: [
          NetImage(item.imageUrl, fallbackIcon: Icons.chair_outlined),
          if (_modelFailed)
            const Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.all(8),
                child: Chip(label: Text('Modèle 3D indisponible hors ligne')),
              ),
            ),
        ],
      );
    }
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.soft, AppColors.peach],
            ),
          ),
          child: Flutter3DViewer(
            src: url,
            controller: _controller,
            progressBarColor: AppColors.primary,
            onLoad: (_) {
              if (mounted) setState(() => _modelLoaded = true);
            },
            onError: (_) {
              if (mounted) setState(() => _modelFailed = true);
            },
          ),
        ),
        if (_modelLoaded)
          Positioned(
            right: 12,
            bottom: 12,
            child: Column(
              children: [
                _RoundButton(
                  icon: _rotating ? Icons.pause : Icons.threed_rotation,
                  tooltip: _rotating ? 'Arrêter la rotation' : 'Rotation automatique',
                  onTap: _toggleRotation,
                ),
                const SizedBox(height: 8),
                _RoundButton(
                  icon: Icons.center_focus_strong,
                  tooltip: 'Recentrer',
                  onTap: _controller.resetCameraOrbit,
                ),
              ],
            ),
          ),
        if (_modelLoaded)
          Positioned(
            left: 12,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(14)),
              child: const Text(
                'Glisse pour tourner · pince pour zoomer',
                style: TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _RoundButton({required this.icon, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) => IconButton.filled(
    tooltip: tooltip,
    style: IconButton.styleFrom(backgroundColor: AppColors.surface, foregroundColor: AppColors.primary),
    onPressed: onTap,
    icon: Icon(icon),
  );
}

/// Une pièce proposée à l'ajout, avec le verdict sur le budget et sur l'espace.
class _RoomChoice extends StatelessWidget {
  final Room room;
  final PurchaseCheck? check;
  const _RoomChoice({required this.room, required this.check});

  @override
  Widget build(BuildContext context) {
    final c = check;
    final ok = c?.canAdd ?? true;
    return ListTile(
      leading: Text(room.type.emoji, style: const TextStyle(fontSize: 24)),
      title: Text(room.name),
      subtitle: c == null
          ? Text('Budget ${_money.format(room.budget)} DT')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _line(
                  c.withinBudget,
                  c.withinBudget
                      ? 'Dans le budget : il restera ${_money.format(c.remainingBudget)} DT'
                      : 'Dépasse le budget de ${_money.format(-c.remainingBudget)} DT',
                ),
                _line(
                  c.fitsRoom && c.enoughSpace,
                  !c.fitsRoom
                      ? 'Ne rentre pas dans ${room.dimensionsLabel}'
                      : c.enoughSpace
                      ? 'Rentre dans ${room.dimensionsLabel}'
                      : 'Pièce trop remplie (${(c.floorUse * 100).round()} % du sol)',
                ),
              ],
            ),
      trailing: Icon(
        ok ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
        color: ok ? AppColors.success : AppColors.error,
      ),
      onTap: () => Navigator.pop(context, room),
    );
  }

  Widget _line(bool good, String text) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Text(
      text,
      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: good ? AppColors.success : AppColors.error),
    ),
  );
}
