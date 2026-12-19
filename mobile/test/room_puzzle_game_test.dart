import 'package:decora/game/puzzle_models.dart';
import 'package:decora/game/room_puzzle_game.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<RoomPuzzleGame> _start(WidgetTester tester, PuzzleLevel level, {void Function(int, int)? onComplete}) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final game = RoomPuzzleGame(level: level, onComplete: onComplete);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: GameWidget(game: game),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return game;
}

Future<void> _drag(WidgetTester tester, Offset from, Offset to) async {
  final g = await tester.startGesture(from);
  await tester.pump();
  await g.moveTo(Offset((from.dx + to.dx) / 2, (from.dy + to.dy) / 2));
  await tester.pump();
  await g.moveTo(to);
  await tester.pump();
  await g.up();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('le jeu se construit sans erreur de taille et pose tous les meubles', (tester) async {
    final game = await _start(tester, kPuzzleLevels.first);
    expect(tester.takeException(), isNull);
    expect(game.pieces.length, 3);
    expect(game.placed.value, 0);
    expect(game.roomRect.width, greaterThan(0));
    for (final p in game.pieces) {
      // au départ, chaque meuble attend dans le plateau, sous la pièce
      expect(p.position.y, greaterThan(game.roomRect.bottom));
    }
  });

  testWidgets('un meuble lâché sur son emplacement reste en place', (tester) async {
    final game = await _start(tester, kPuzzleLevels.first);
    final piece = game.pieces.first;
    final from = Offset(piece.position.x, piece.position.y);
    final target = game.slotCenter(piece.spec);
    await _drag(tester, from, Offset(target.x, target.y));

    expect(game.placed.value, 1);
    expect(piece.locked, isTrue);
    expect((piece.position - target).length, lessThan(1));
    expect(game.mistakes.value, 0);
  });

  testWidgets('un meuble lâché au mauvais endroit compte une erreur et revient au plateau', (tester) async {
    final game = await _start(tester, kPuzzleLevels.first);
    final piece = game.pieces.first;
    final from = Offset(piece.position.x, piece.position.y);
    final back = piece.trayPosition.clone();
    final wrong = game.slotCenter(game.pieces.last.spec);
    // Choisit un point de la pièce loin de l'emplacement du meuble déplacé.
    final target = game.slotCenter(piece.spec);
    final far = (wrong - target).length > game.snapTolerance
        ? wrong
        : Vector2(game.roomRect.left + 30, game.roomRect.bottom - 30);
    await _drag(tester, from, Offset(far.x, far.y));

    expect(game.placed.value, 0);
    expect(game.mistakes.value, 1);
    expect(piece.locked, isFalse);
    expect((piece.position - back).length, lessThan(1));
  });

  testWidgets('placer tous les meubles termine le niveau et envoie le résultat', (tester) async {
    int? doneMistakes;
    final game = await _start(tester, kPuzzleLevels.first, onComplete: (s, m) => doneMistakes = m);
    for (final piece in List.of(game.pieces)) {
      final from = Offset(piece.position.x, piece.position.y);
      final t = game.slotCenter(piece.spec);
      await _drag(tester, from, Offset(t.x, t.y));
    }
    expect(game.placed.value, 3);
    expect(game.finished, isTrue);
    expect(doneMistakes, 0);
  });

  testWidgets('un meuble bien placé déclenche des confettis qui disparaissent ensuite', (tester) async {
    final game = await _start(tester, kPuzzleLevels.first);
    final piece = game.pieces.first;
    final target = game.slotCenter(piece.spec);
    await _drag(tester, Offset(piece.position.x, piece.position.y), Offset(target.x, target.y));

    int confetti() => game.children.whereType<ParticleSystemComponent>().length;
    expect(confetti(), greaterThan(0));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(confetti(), 0, reason: 'les particules se retirent seules après leur durée de vie');
  });

  testWidgets('les 5 niveaux se construisent sans erreur', (tester) async {
    for (final level in kPuzzleLevels) {
      final game = await _start(tester, level);
      expect(tester.takeException(), isNull, reason: 'niveau ${level.number}');
      expect(game.pieces.length, level.pieces.length);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
