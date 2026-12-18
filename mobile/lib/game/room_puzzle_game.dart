import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/text.dart';
import 'package:flutter/animation.dart' show Curves;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import 'puzzle_models.dart';

const _wood = Color(0xFFF1D9B8);
const _woodLine = Color(0xFFDDBF93);
const _terracotta = AppColors.primary;
const _sage = AppColors.secondary;

/// Mini-jeu : glisse chaque meuble depuis le bas vers son emplacement dans la pièce.
class RoomPuzzleGame extends FlameGame {
  RoomPuzzleGame({required this.level, this.onComplete});

  final PuzzleLevel level;
  final void Function(int seconds, int mistakes)? onComplete;

  /// Ces valeurs alimentent l'affichage Flutter au-dessus du jeu.
  final ValueNotifier<int> placed = ValueNotifier(0);
  final ValueNotifier<int> mistakes = ValueNotifier(0);
  final ValueNotifier<int> elapsed = ValueNotifier(0);

  final Map<String, _Slot> _slots = {};
  final List<PuzzlePiece> _pieces = [];
  late final _Room _room;
  bool _built = false;
  bool finished = false;
  double _time = 0;

  Rect roomRect = Rect.zero;

  @visibleForTesting
  List<PuzzlePiece> get pieces => List.unmodifiable(_pieces);

  @override
  Color backgroundColor() => AppColors.background;

  @override
  Future<void> onLoad() async {
    // `size` est disponible ici (et pas dans le constructeur).
    _room = _Room();
    await add(_room);

    for (final spec in level.pieces) {
      final slot = _Slot(spec);
      _slots[spec.id] = slot;
      await add(slot);
    }

    final order = [...level.pieces]..shuffle();
    for (final spec in order) {
      final piece = PuzzlePiece(spec, level.pieces.indexOf(spec));
      _pieces.add(piece);
      await add(piece);
    }
    _built = true;
    _layout();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (_built) _layout();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (finished || !_built) return;
    _time += dt;
    final s = _time.floor();
    if (s != elapsed.value) elapsed.value = s;
  }

  /// Place la pièce en haut et le plateau de meubles en bas.
  void _layout() {
    const margin = 14.0;
    final trayHeight = size.y * 0.30;
    roomRect = Rect.fromLTWH(margin, margin, size.x - margin * 2, size.y - trayHeight - margin * 2);
    _room
      ..position = Vector2(roomRect.left, roomRect.top)
      ..size = Vector2(roomRect.width, roomRect.height);

    for (final slot in _slots.values) {
      slot
        ..size = Vector2(slot.spec.w * roomRect.width, slot.spec.h * roomRect.height)
        ..position = slotCenter(slot.spec);
    }

    final n = _pieces.length;
    final cols = n <= 3 ? n : 3;
    final rows = (n / cols).ceil();
    final trayTop = roomRect.bottom + margin;
    final cellW = (size.x - margin * 2) / cols;
    final cellH = (size.y - trayTop - margin) / rows;

    for (var i = 0; i < n; i++) {
      final piece = _pieces[i];
      final w = piece.spec.w * roomRect.width;
      final h = piece.spec.h * roomRect.height;
      piece.size = Vector2(w, h);
      piece.trayScale = ((cellW * 0.86) / w).clamp(0.0, 1.0).toDouble();
      final scaleH = ((cellH * 0.86) / h).clamp(0.0, 1.0).toDouble();
      if (scaleH < piece.trayScale) piece.trayScale = scaleH;
      piece.trayPosition = Vector2(
        margin + cellW * (i % cols) + cellW / 2,
        trayTop + cellH * (i ~/ cols) + cellH / 2,
      );
      if (piece.locked) {
        piece.position = slotCenter(piece.spec);
      } else if (!piece.isDragged) {
        piece.position = piece.trayPosition.clone();
        piece.scale = Vector2.all(piece.trayScale);
      }
    }
  }

  Vector2 slotCenter(PuzzlePieceSpec spec) =>
      Vector2(roomRect.left + spec.x * roomRect.width, roomRect.top + spec.y * roomRect.height);

  double get snapTolerance => (roomRect.shortestSide * 0.16).clamp(36.0, 120.0).toDouble();

  /// Appelé quand le joueur relâche un meuble.
  void dropPiece(PuzzlePiece piece) {
    final target = slotCenter(piece.spec);
    final distance = (piece.position - target).length;

    if (PuzzleScoring.isSnapped(distance, snapTolerance)) {
      piece
        ..locked = true
        ..priority = 1;
      piece.add(MoveEffect.to(target, EffectController(duration: 0.15)));
      _slots[piece.spec.id]?.filled = true;
      HapticFeedback.lightImpact();
      placed.value++;
      if (placed.value == _pieces.length) _finish();
      return;
    }

    // Une erreur compte seulement si le meuble est lâché dans la pièce.
    if (roomRect.contains(Offset(piece.position.x, piece.position.y))) {
      mistakes.value++;
      HapticFeedback.mediumImpact();
    }
    piece
      ..priority = 2
      ..add(MoveEffect.to(piece.trayPosition.clone(), EffectController(duration: 0.25, curve: Curves.easeOut)))
      ..add(ScaleEffect.to(Vector2.all(piece.trayScale), EffectController(duration: 0.25)));
  }

  void _finish() {
    finished = true;
    for (final p in _pieces) {
      p.add(ScaleEffect.by(
        Vector2.all(1.07),
        EffectController(duration: 0.18, reverseDuration: 0.18, startDelay: 0.05 * _pieces.indexOf(p)),
      ));
    }
    onComplete?.call(elapsed.value, mistakes.value);
  }

  @override
  void onRemove() {
    placed.dispose();
    mistakes.dispose();
    elapsed.dispose();
    super.onRemove();
  }
}

/// Le sol de la pièce.
class _Room extends PositionComponent {
  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, width, height);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(18));
    canvas.drawRRect(rrect, Paint()..color = _wood);

    canvas.save();
    canvas.clipRRect(rrect);
    final line = Paint()
      ..color = _woodLine
      ..strokeWidth = 1.2;
    for (double y = 28; y < height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(width, y), line);
    }
    canvas.restore();

    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = const Color(0xFF8B6F5A),
    );
  }
}

/// Emplacement cible d'un meuble (contour + emoji en filigrane).
class _Slot extends PositionComponent {
  _Slot(this.spec) : super(anchor: Anchor.center, priority: 0);

  final PuzzlePieceSpec spec;
  bool filled = false;

  @override
  void render(Canvas canvas) {
    final rrect = RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, width, height), const Radius.circular(10));
    canvas.drawRRect(rrect, Paint()..color = (filled ? _sage : _terracotta).withValues(alpha: filled ? 0.25 : 0.10));
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = (filled ? _sage : _terracotta).withValues(alpha: 0.65),
    );
    if (!filled) _drawEmoji(canvas, spec.emoji, width, height, 0.35);
  }
}

/// Un meuble que le joueur fait glisser.
class PuzzlePiece extends PositionComponent with DragCallbacks, HasGameReference<RoomPuzzleGame> {
  PuzzlePiece(this.spec, int index)
      : _color = [
          const Color(0xFFFF8A65),
          const Color(0xFF35C2B0),
          const Color(0xFFFFCA4D),
          const Color(0xFF6C9BFF),
          const Color(0xFFB07CFF),
          const Color(0xFFFF7FA0),
        ][index % 6],
        super(anchor: Anchor.center, priority: 2);

  final PuzzlePieceSpec spec;
  final Color _color;
  Vector2 trayPosition = Vector2.zero();
  double trayScale = 0.5;
  bool locked = false;

  @override
  void render(Canvas canvas) {
    final rrect = RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, width, height), const Radius.circular(10));
    canvas.drawRRect(rrect.shift(const Offset(0, 3)), Paint()..color = const Color(0x33000000));
    canvas.drawRRect(rrect, Paint()..color = _color);
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = locked ? _sage : const Color(0xFFFFFFFF),
    );
    _drawEmoji(canvas, spec.emoji, width, height, 0.55);
  }

  @override
  void onDragStart(DragStartEvent event) {
    if (locked || game.finished) return;
    super.onDragStart(event);
    priority = 100;
    children.whereType<Effect>().toList().forEach((e) => e.removeFromParent());
    scale = Vector2.all(1);
    HapticFeedback.selectionClick();
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (locked || game.finished) return;
    position += event.localDelta;
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    if (locked || game.finished) return;
    game.dropPiece(this);
  }
}

void _drawEmoji(Canvas canvas, String emoji, double w, double h, double factor) {
  final fontSize = (w < h ? w : h) * factor;
  TextPaint(style: TextStyle(fontSize: fontSize)).render(
    canvas,
    emoji,
    Vector2(w / 2, h / 2),
    anchor: Anchor.center,
  );
}
