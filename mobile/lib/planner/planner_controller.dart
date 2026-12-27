import 'package:flutter/foundation.dart';

import 'auto_layout.dart';
import 'camera.dart';
import 'layout_advisor.dart';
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

  /// Source d'idées de l'IA (null = pas d'IA disponible) et informations sur la pièce qu'elle reçoit.
  final LayoutAdvisor? advisor;
  final String style;
  final String type;

  List<PlanItem> _items;
  String? selectedId;

  /// Message à afficher à l'utilisateur (ex. « plus de place »), puis effacé.
  String? notice;

  /// Idée en attente d'être appliquée (affichée à l'utilisateur) et état de la demande à l'IA.
  LayoutSuggestion? suggestion;
  bool aiBusy = false;

  /// Couleurs des murs et du sol (null = par défaut).
  int? wallColor;
  int? floorColor;

  void paintRoom({int? wall, int? floor}) {
    wallColor = wall ?? wallColor;
    floorColor = floor ?? floorColor;
    notifyListeners();
  }

  bool _dragging = false;
  bool _moved = false;
  Vec3 _grab = const Vec3(0, 0, 0);

  PlannerController({
    required this.room,
    required List<PlanItem> items,
    this.openings = const [],
    this.onPersist,
    this.advisor,
    this.style = '',
    this.type = '',
  }) : _items = List.of(items),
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
      ..farLimit = fresh.farLimit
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

  /// Pose (ou déplace) un meuble à l'endroit où on le lâche, dans une zone de [w] × [h].
  bool placeAt(String id, double sx, double sy, double w, double h) {
    final item = _items.where((i) => i.id == id).firstOrNull;
    final floor = camera.rayThrough(sx, sy, w, h).hitHorizontalPlane(0);
    if (item == null || floor == null) return false;
    final wanted = Placement(floor.x, floor.z, item.placement?.rotationDeg ?? 0);
    final spot = LayoutEngine.snapToWalls(room, item, LayoutEngine.clamp(room, item, wanted));
    if (LayoutEngine.collides(item, spot, _others(item))) {
      notice = 'Il y a déjà un meuble à cet endroit.';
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

  /// Applique une disposition. Avec [replaceAll], les meubles absents de [layout] retournent dans le plateau.
  void applyLayout(Map<String, Placement> layout, {bool replaceAll = false}) {
    final changed = <PlanItem>[];
    _items = [
      for (final i in _items)
        if (layout.containsKey(i.id))
          _applied(i, layout[i.id]!, changed)
        else if (replaceAll && i.isPlaced)
          _applied(i, const Placement(0, 0), changed).withPlacement(null)
        else
          i,
    ];
    if (changed.isNotEmpty) onPersist?.call(changed.map((c) => _items.firstWhere((i) => i.id == c.id)).toList());
    notifyListeners();
  }

  /// Agencement automatique (sans réseau) : réorganise tous les meubles comme un décorateur.
  void autoArrange() {
    if (_items.isEmpty) return;
    final layout = AutoLayout.arrange(room, _items, openings: openings);
    applyLayout(layout, replaceAll: true);
    final left = _items.where((i) => !i.isPlaced).length;
    notice = left == 0
        ? 'Pièce aménagée : tout est à sa place.'
        : '$left meuble${left > 1 ? 's' : ''} ne tien${left > 1 ? 'nent' : 't'} pas dans la pièce.';
    notifyListeners();
  }

  /// Demande une idée d'agencement à l'IA. Si elle est indisponible, on propose l'agencement automatique.
  Future<void> askAi() async {
    if (_items.isEmpty || aiBusy) return;
    aiBusy = true;
    suggestion = null;
    notifyListeners();
    try {
      final raw = await advisor!.suggest(room: room, style: style, type: type, items: _items, openings: openings);
      final fitted = raw.fitted(room, _items);
      suggestion = fitted.placements.isEmpty ? _fallback(raw.tips) : fitted;
    } catch (_) {
      suggestion = _fallback(const []);
      notice = "L'IA est indisponible : voici l'agencement automatique à la place.";
    } finally {
      aiBusy = false;
      notifyListeners();
    }
  }

  LayoutSuggestion _fallback(List<String> tips) => LayoutSuggestion(
    summary: 'Agencement automatique : gros meubles contre les murs, chaises face à la table, lampes dans les coins.',
    tips: tips,
    placements: AutoLayout.arrange(room, _items, openings: openings),
  );

  /// Applique l'idée affichée.
  void acceptSuggestion() {
    final s = suggestion;
    if (s == null) return;
    suggestion = null;
    applyLayout(s.placements, replaceAll: true);
  }

  void dismissSuggestion() {
    suggestion = null;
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
