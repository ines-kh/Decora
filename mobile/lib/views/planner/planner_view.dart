import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../planner/layout.dart';
import '../../planner/plan_adapter.dart';
import '../../planner/planner_controller.dart';
import '../../planner/scene_painter.dart';

/// La pièce en 3D (tourne à 360°) avec ses commandes : plateau, rotation, retrait.
class PlannerView extends StatefulWidget {
  final PlannerController controller;

  /// Boutons supplémentaires affichés sous la scène (agencement automatique, idées de l'IA…).
  final Widget? extraActions;

  /// Texte d'aide affiché sur la scène.
  final String hint;

  /// Dessine la zone libre devant les portes (utile dans le jeu).
  final bool showClearance;

  const PlannerView({
    super.key,
    required this.controller,
    this.extraActions,
    this.hint = 'Glisse pour tourner à 360° · pince ou molette pour zoomer',
    this.showClearance = false,
  });

  @override
  State<PlannerView> createState() => _PlannerViewState();
}

class _PlannerViewState extends State<PlannerView> {
  final _pointers = <int, Offset>{};
  double _pinchDistance = 0;
  bool _ignoreSingle = false;

  final _sceneKey = GlobalKey();

  PlannerController get c => widget.controller;

  /// Meuble lâché sur la scène : on le pose à cet endroit.
  void _drop(DragTargetDetails<String> details) {
    final box = _sceneKey.currentContext!.findRenderObject()! as RenderBox;
    final at = box.globalToLocal(details.offset);
    c.placeAt(details.data, at.dx, at.dy, box.size.width, box.size.height);
  }

  @override
  void initState() {
    super.initState();
    c.addListener(_showNotice);
  }

  @override
  void dispose() {
    c.removeListener(_showNotice);
    super.dispose();
  }

  void _showNotice() {
    final message = c.notice;
    if (message == null) return;
    c.clearNotice();
    if (mounted) showAppSnack(context, message, error: true);
  }

  double _distance() {
    final pts = _pointers.values.toList();
    return (pts[0] - pts[1]).distance;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            key: _sceneKey,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.soft, AppColors.peach],
              ),
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                final w = box.maxWidth, h = box.maxHeight;
                return Stack(
                  children: [
                    DragTarget<String>(
                      onAcceptWithDetails: _drop,
                      builder: (context, _, _) => Listener(
                        behavior: HitTestBehavior.opaque,
                        onPointerSignal: (e) {
                          if (e is PointerScrollEvent) c.zoom(1 - e.scrollDelta.dy * 0.0012);
                        },
                        onPointerDown: (e) {
                          _pointers[e.pointer] = e.localPosition;
                          if (_pointers.length == 1) {
                            _ignoreSingle = false;
                            c.pointerDown(e.localPosition.dx, e.localPosition.dy, w, h);
                          } else {
                            c.pointerUp();
                            _ignoreSingle = true;
                            if (_pointers.length == 2) _pinchDistance = _distance();
                          }
                        },
                        onPointerMove: (e) {
                          if (!_pointers.containsKey(e.pointer)) return;
                          _pointers[e.pointer] = e.localPosition;
                          if (_pointers.length >= 2) {
                            final d = _distance();
                            if (_pinchDistance > 0) c.zoom(d / _pinchDistance);
                            _pinchDistance = d;
                          } else if (!_ignoreSingle) {
                            c.pointerMove(e.localPosition.dx, e.localPosition.dy, e.delta.dx, e.delta.dy, w, h);
                          }
                        },
                        onPointerUp: _release,
                        onPointerCancel: _release,
                        child: CustomPaint(
                          size: Size(w, h),
                          painter: RoomScenePainter(
                            wallColor: c.wallColor == null ? RoomScenePainter.defaultWall : Color(c.wallColor!),
                            floorColor: c.floorColor == null ? RoomScenePainter.defaultFloor : Color(c.floorColor!),
                            camera: c.camera,
                            room: c.room,
                            items: c.items,
                            openings: c.openings,
                            selectedId: c.selectedId,
                            showClearance: widget.showClearance,
                            repaint: c,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 10,
                      child: IgnorePointer(
                        child: Text(
                          widget.hint,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.night.withValues(alpha: 0.6), fontSize: 11.5),
                        ),
                      ),
                    ),
                    const Positioned(left: 10, top: 10, child: _Badge360()),
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Column(
                        children: [
                          _RoundButton(icon: Icons.add, tooltip: 'Zoom avant', onTap: () => c.zoom(1.2)),
                          const SizedBox(height: 8),
                          _RoundButton(icon: Icons.remove, tooltip: 'Zoom arrière', onTap: () => c.zoom(1 / 1.2)),
                          const SizedBox(height: 8),
                          _RoundButton(icon: Icons.center_focus_strong, tooltip: 'Recentrer', onTap: c.resetCamera),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        ListenableBuilder(
          listenable: c,
          builder: (context, _) => _BottomPanel(controller: c, extraActions: widget.extraActions),
        ),
      ],
    );
  }

  void _release(PointerEvent e) {
    _pointers.remove(e.pointer);
    if (_pointers.isEmpty) {
      c.pointerUp();
      _ignoreSingle = false;
      _pinchDistance = 0;
    }
  }
}

class _Badge360 extends StatelessWidget {
  const _Badge360();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(gradient: AppGradients.hero, borderRadius: BorderRadius.circular(20)),
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.threesixty_rounded, size: 18, color: Colors.white),
        SizedBox(width: 4),
        Text(
          '360°',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5),
        ),
      ],
    ),
  );
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _RoundButton({required this.icon, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) => IconButton.filled(
    tooltip: tooltip,
    onPressed: onTap,
    icon: Icon(icon, size: 20),
    style: IconButton.styleFrom(
      backgroundColor: AppColors.surface.withValues(alpha: 0.9),
      foregroundColor: AppColors.night,
    ),
  );
}

class _BottomPanel extends StatelessWidget {
  final PlannerController controller;
  final Widget? extraActions;
  const _BottomPanel({required this.controller, required this.extraActions});

  @override
  Widget build(BuildContext context) {
    final selected = controller.selected;
    final items = controller.items;
    return Material(
      color: AppColors.background,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (selected != null && selected.isPlaced) _SelectionBar(controller: controller, item: selected),
              if (items.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Meubles de la pièce · ${controller.placed.length}/${items.length} placés',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                ),
                Text(
                  'Touche un meuble, ou garde le doigt dessus et glisse-le dans la pièce.',
                  style: TextStyle(fontSize: 11, color: AppColors.muted),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 118,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [for (final item in items) _FurnitureCard(controller: controller, item: item)],
                  ),
                ),
              ] else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    'Ajoute des meubles à la pièce pour les placer en 3D.',
                    style: TextStyle(color: AppColors.muted),
                  ),
                ),
              if (extraActions != null) Padding(padding: const EdgeInsets.only(top: 8), child: extraActions),
            ],
          ),
        ),
      ),
    );
  }
}

/// Un meuble de la pièce : photo, nom et état. Toucher = placer ou choisir ; glisser = poser où l'on veut.
class _FurnitureCard extends StatelessWidget {
  final PlannerController controller;
  final PlanItem item;
  const _FurnitureCard({required this.controller, required this.item});

  Widget _picture(double size) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: item.imageUrl == null || item.imageUrl!.isEmpty
        ? Container(
            width: size,
            height: size,
            color: AppColors.peach,
            alignment: Alignment.center,
            child: Text(categoryEmoji[item.category] ?? '📦', style: TextStyle(fontSize: size * 0.5)),
          )
        : NetImage(item.imageUrl, width: size, height: size, fallbackIcon: Icons.chair_outlined),
  );

  @override
  Widget build(BuildContext context) {
    final selected = controller.selectedId == item.id;
    final card = Container(
      width: 92,
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: selected ? AppColors.primary : AppColors.hairline, width: selected ? 2 : 1),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              _picture(56),
              if (item.isPlaced)
                const Positioned(right: 2, top: 2, child: Icon(Icons.check_circle, size: 16, color: AppColors.success)),
              if (item.modelUrl != null && item.modelUrl!.isNotEmpty)
                Positioned(
                  left: 0,
                  bottom: 0,
                  child: Tooltip(
                    message: 'Voir le modèle 3D',
                    child: GestureDetector(
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (_) => _ModelDialog(item: item),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.view_in_ar, size: 15, color: Colors.white),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.night),
          ),
          Text(
            item.isPlaced ? 'Dans la pièce' : 'À placer',
            style: TextStyle(fontSize: 10, color: item.isPlaced ? AppColors.success : AppColors.primary),
          ),
        ],
      ),
    );
    return LongPressDraggable<String>(
      data: item.id,
      delay: const Duration(milliseconds: 250),
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: Material(
          color: Colors.transparent,
          child: Opacity(opacity: 0.85, child: _picture(64)),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.4, child: card),
      child: GestureDetector(
        onTap: () => item.isPlaced ? controller.select(item.id) : controller.place(item.id),
        child: card,
      ),
    );
  }
}

/// Le vrai modèle 3D du meuble, à tourner avec le doigt.
class _ModelDialog extends StatelessWidget {
  final PlanItem item;
  const _ModelDialog({required this.item});

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(item.name, style: const TextStyle(fontSize: 17)),
    content: SizedBox(width: 300, height: 300, child: Flutter3DViewer(src: item.modelUrl!)),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer'))],
  );
}

class _SelectionBar extends StatelessWidget {
  final PlannerController controller;
  final PlanItem item;
  const _SelectionBar({required this.controller, required this.item});

  @override
  Widget build(BuildContext context) {
    final p = item.placement!;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Text(categoryEmoji[item.category] ?? '📦', style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  '${item.width.round()} × ${item.depth.round()} cm · ${p.rotationDeg.round()}°',
                  style: TextStyle(fontSize: 11.5, color: AppColors.muted),
                ),
              ],
            ),
          ),
          _Tool(
            icon: Icons.rotate_90_degrees_ccw,
            tooltip: 'Tourner de 90° à gauche',
            onTap: () => controller.rotateSelected(-90),
          ),
          _Tool(
            icon: Icons.rotate_left,
            tooltip: 'Tourner de 15° à gauche',
            onTap: () => controller.rotateSelected(-15),
          ),
          _Tool(
            icon: Icons.rotate_right,
            tooltip: 'Tourner de 15° à droite',
            onTap: () => controller.rotateSelected(15),
          ),
          _Tool(
            icon: Icons.rotate_90_degrees_cw,
            tooltip: 'Tourner de 90° à droite',
            onTap: () => controller.rotateSelected(90),
          ),
          _Tool(
            icon: Icons.delete_outline,
            tooltip: 'Retirer de la pièce',
            color: AppColors.error,
            onTap: controller.removeSelected,
          ),
        ],
      ),
    );
  }
}

class _Tool extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color? color;
  const _Tool({required this.icon, required this.tooltip, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onTap,
    icon: Icon(icon, color: color ?? AppColors.primary, size: 22),
    visualDensity: VisualDensity.compact,
  );
}

/// Boutons d'aide à l'aménagement : agencement automatique et idées de l'IA.
class PlannerHelpers extends StatefulWidget {
  final PlannerController controller;
  const PlannerHelpers({super.key, required this.controller});

  @override
  State<PlannerHelpers> createState() => _PlannerHelpersState();
}

class _PlannerHelpersState extends State<PlannerHelpers> {
  PlannerController get c => widget.controller;
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    c.addListener(_maybeShowSheet);
  }

  @override
  void dispose() {
    c.removeListener(_maybeShowSheet);
    super.dispose();
  }

  void _maybeShowSheet() {
    if (c.suggestion == null || _sheetOpen || !mounted) return;
    _sheetOpen = true;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _SuggestionSheet(controller: c),
    ).whenComplete(() {
      _sheetOpen = false;
      if (c.suggestion != null) c.dismissSuggestion();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final empty = c.items.isEmpty;
        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: empty || c.aiBusy ? null : c.autoArrange,
                icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
                label: const Text('Agencer pour moi'),
              ),
            ),
            if (c.advisor != null) ...[
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: empty || c.aiBusy ? null : c.askAi,
                  icon: c.aiBusy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.auto_awesome_rounded, size: 18),
                  label: Text(c.aiBusy ? 'Réflexion…' : 'Idées de l\'IA'),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _SuggestionSheet extends StatelessWidget {
  final PlannerController controller;
  const _SuggestionSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    final s = controller.suggestion!;
    final names = {for (final i in controller.items) i.id: i.name};
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          children: [
            const Text('Idée d\'aménagement', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            if (s.summary.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(s.summary)),
            if (s.reasons.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text('Pourquoi ici ?', style: TextStyle(fontWeight: FontWeight.w800)),
              for (final e in s.reasons.entries)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('• ${names[e.key] ?? ''} : ${e.value}', style: const TextStyle(fontSize: 13)),
                ),
            ],
            if (s.tips.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text('Conseils', style: TextStyle(fontWeight: FontWeight.w800)),
              for (final t in s.tips)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('💡 '),
                      Expanded(child: Text(t, style: const TextStyle(fontSize: 13))),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Ignorer')),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: () {
                      controller.acceptSuggestion();
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Appliquer dans la pièce'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
