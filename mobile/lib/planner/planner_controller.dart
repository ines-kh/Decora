import 'package:flutter/foundation.dart';

import 'camera.dart';
import 'layout.dart';
import 'openings.dart';
import 'vec3.dart';
import 'furniture_model.dart';

/// Toute la logique du planificateur 3D : caméra, sélection, déplacement et rotation des meubles.
/// L'écran se contente d'afficher et de transmettre les gestes.
class PlannerController extends ChangeNotifier {
  final RoomSpace room;
  final List<RoomOpening> openings;
  final OrbitCamera camera;

  /// Appelé quand des meubles ont changé de place (pour les enregistrer).
  final void Function(List<PlanItem> changed)? onPersist;

  List<PlanItem> _items;
  String? selectedId;

  /// Message à afficher à l'utilisateur (ex. « plus de place »), puis effacé.
  String? notice;

  bool _dragging = false;
  bool _moved = false;
  Vec3 _grab = const Vec3(0, 0, 0);

  PlannerController({required this.room, required List<PlanItem> items, this.openings = const [], this.onPersist})
    : _items = List.of(items),
      camera = OrbitCamera.framing(room.width, room.length);

  List<PlanItem> get items => List.unmodifiable(_items);
  List<PlanItem> get placed => _items.where((i) => i.isPlaced).toList();
  List<PlanItem> get unplaced => _items.where((i) => !i.isPlaced).toList();
  PlanItem? get selected => selectedId == null ? null : _items.where((i) => i.id == selectedId).firstOrNull;

  bool get isDragging => _dragging && _moved;

  /// Met à jour la liste quand les meubles changent ailleurs (ajout, suppression, enregistrement).
  void syncItems(List<PlanItem> fresh) {
    if (_dragging && _moved) return;
    _items = List.of(fresh);
    if (selectedId != null && !_items.any((i) => i.id == selectedId)) selectedId = null;
    notifyListeners();
  }

  void select(String? id) {
    selectedId = id;
    notifyListeners();
  }

  void clearNotice() => notice = null;

  void _replace(PlanItem updated) {
    _items = [for (final i in _items) i.id == updated.id ? updated : i];
  }

  Iterable<PlanItem> _others(PlanItem item) => _items.where((i) => i.id != item.id && i.isPlaced);

  // --- Gestes sur la scène

  /// Doigt posé en ([sx], [sy]) dans une zone de [w] × [h] : saisit un meuble ou prépare la rotation de la caméra.
  void pointerDown(double sx, double sy, double w, double h) {
    final ray = camera.rayThrough(sx, sy, w, h);
    final hit = ItemPicker.pick(ray, placed);
    _moved = false;
    if (hit != null) {
      selectedId = hit.id;
      _dragging = true;
      final floor = ray.hitHorizontalPlane(0);
      final p = hit.placement!;
      _grab = floor == null ? const Vec3(0, 0, 0) : Vec3(floor.x - p.x, 0, floor.z - p.z);
    } else {
      _dragging = false;
    }
    notifyListeners();
  }

  void pointerMove(double sx, double sy, double dx, double dy, double w, double h) {
    if (_dragging) {
      final item = selected;
      final floor = camera.rayThrough(sx, sy, w, h).hitHorizontalPlane(0);
      if (item == null || floor == null) return;
      final wanted = Placement(floor.x - _grab.x, floor.z - _grab.z, item.placement!.rotationDeg);
      final next = LayoutEngine.move(room, item, wanted, _others(item));
      if (next != item.placement) {
        _replace(item.withPlacement(next));
        _moved = true;
      }
    } else {
      camera.orbit(dx, dy);
      _moved = true;
    }
    notifyListeners();
  }

  void pointerUp() {
    if (_dragging) {
      final item = selected;
      if (_moved && item != null) onPersist?.call([item]);
    } else if (!_moved) {
      selectedId = null; // toucher le vide désélectionne
    }
    _dragging = false;
    _moved = false;
    notifyListeners();
  }

  void zoom(double factor) {
    camera.zoom(factor);
    notifyListeners();
  }

  void resetCamera() {
    final fresh = OrbitCamera.framing(room.width, room.length);
    camera
      ..yaw = fresh.yaw
      ..pitch = fresh.pitch
      ..distance = fresh.distance;
    notifyListeners();
  }

  // --- Actions sur le meuble choisi

  /// Pose un meuble du plateau dans la première place libre.
  bool place(String id) {
    final item = _items.where((i) => i.id == id).firstOrNull;
    if (item == null || item.isPlaced) return false;
    final spot = LayoutEngine.findFreeSpot(room, item, placed);
    if (spot == null) {
      notice = 'Plus de place pour « ${item.name} » dans cette pièce.';
      notifyListeners();
      return false;
    }
    final next = item.withPlacement(spot);
    _replace(next);
    selectedId = id;
    onPersist?.call([next]);
    notifyListeners();
    return true;
  }

  bool rotateSelected(double deltaDeg) {
    final item = selected;
    if (item == null || !item.isPlaced) return false;
    final p = LayoutEngine.rotate(room, item, deltaDeg, _others(item));
    if (p == null) {
      notice = 'Pas assez de place pour tourner « ${item.name} ».';
      notifyListeners();
      return false;
    }
    final next = item.withPlacement(p);
    _replace(next);
    onPersist?.call([next]);
    notifyListeners();
    return true;
  }

  /// Sort le meuble de la pièce (il retourne dans le plateau).
  void removeSelected() {
    final item = selected;
    if (item == null || !item.isPlaced) return;
    final next = item.withPlacement(null);
    _replace(next);
    selectedId = null;
    onPersist?.call([next]);
    notifyListeners();
  }

  /// Applique une disposition complète (agencement automatique ou proposé par l'IA).
  void applyLayout(Map<String, Placement> layout) {
    final changed = <PlanItem>[];
    _items = [
      for (final i in _items)
        if (layout.containsKey(i.id)) _applied(i, layout[i.id]!, changed) else i,
    ];
    if (changed.isNotEmpty) onPersist?.call(changed);
    notifyListeners();
  }

  PlanItem _applied(PlanItem item, Placement p, List<PlanItem> changed) {
    final next = item.withPlacement(p);
    changed.add(next);
    return next;
  }

  /// Remet tous les meubles dans le plateau.
  void clearAll() {
    final cleared = [
      for (final i in _items)
        if (i.isPlaced) i.withPlacement(null),
    ];
    _items = [for (final i in _items) i.isPlaced ? i.withPlacement(null) : i];
    selectedId = null;
    if (cleared.isNotEmpty) onPersist?.call(cleared);
    notifyListeners();
  }
}
