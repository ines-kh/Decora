import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/room.dart';
import '../../core/di/locator.dart';
import '../../planner/layout.dart';
import '../../planner/layout_advisor.dart';
import '../../planner/plan_adapter.dart';
import '../../planner/planner_controller.dart';
import '../../viewmodels/room_detail_viewmodel.dart';
import 'color_sheet.dart';
import 'planner_view.dart';

/// La pièce de l'utilisateur en 3D : il y place ses meubles comme dans la réalité.
class PlannerScreen extends StatefulWidget {
  final Room room;
  const PlannerScreen({super.key, required this.room});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  late final PlannerController _controller;

  @override
  void initState() {
    super.initState();
    final vm = context.read<RoomDetailViewModel>();
    _controller = PlannerController(
      room: widget.room.toSpace(),
      items: vm.items.map((i) => i.toPlanItem()).toList(),
      onPersist: _persist,
      advisor: locator<LayoutAdvisor>(),
      style: widget.room.style,
      type: widget.room.type.label,
    );
    final room = vm.room ?? widget.room;
    _controller.wallColor = room.wallColor;
    _controller.floorColor = room.floorColor;
  }

  /// Enregistre dans Firestore la place des meubles qui viennent de bouger.
  void _persist(List<PlanItem> changed) {
    final vm = context.read<RoomDetailViewModel>();
    final byId = {for (final i in vm.items) i.id: i};
    final updated = [
      for (final c in changed)
        if (byId[c.id] != null) byId[c.id]!.withPlacement(c.placement),
    ];
    vm.savePlacements(updated);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RoomDetailViewModel>();
    // Les meubles ajoutés ou modifiés ailleurs apparaissent dans le plateau.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.syncItems(vm.items.map((i) => i.toPlanItem()).toList());
    });
    final room = widget.room;
    return Scaffold(
      appBar: AppBar(
        title: Text('Vue 3D · ${room.name}'),
        actions: [
          IconButton(
            tooltip: 'Personnaliser les couleurs',
            icon: const Icon(Icons.palette_outlined),
            onPressed: () => showColorSheet(
              context,
              _controller,
              onSave: (wall, floor) => vm.saveColors(vm.room ?? room, wall: wall, floor: floor),
            ),
          ),
          IconButton(
            tooltip: 'Tout remettre dans le plateau',
            icon: const Icon(Icons.layers_clear_outlined),
            onPressed: _controller.placed.isEmpty ? null : _controller.clearAll,
          ),
        ],
      ),
      body: PlannerView(
        controller: _controller,
        extraActions: PlannerHelpers(controller: _controller),
      ),
    );
  }
}
