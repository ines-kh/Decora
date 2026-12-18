import 'package:decora/planner/layout.dart';
import 'package:decora/planner/layout_advisor.dart';
import 'package:decora/planner/openings.dart';
import 'package:decora/planner/planner_controller.dart';
import 'package:flutter_test/flutter_test.dart';

PlanItem _i(String id, String category, double w, double d, [double h = 80]) =>
    PlanItem(id: id, name: id, category: category, width: w, depth: d, height: h);

class _Advisor implements LayoutAdvisor {
  final LayoutSuggestion? answer;
  final bool fail;
  _Advisor({this.answer, this.fail = false});

  @override
  Future<LayoutSuggestion> suggest({
    required RoomSpace room,
    required String style,
    required String type,
    required List<PlanItem> items,
    List<RoomOpening> openings = const [],
  }) async {
    if (fail) throw Exception('réseau');
    return answer!;
  }
}

void main() {
  const room = RoomSpace(400, 500);
  final items = [
    _i('lit', 'Lit', 160, 200, 100),
    _i('armoire', 'Armoire', 100, 55, 200),
    _i('chaise', 'Chaise', 45, 45),
  ];

  test('la réponse du serveur est lue, y compris les raisons et conseils', () {
    final s = LayoutSuggestion.fromJson({
      'summary': 'Lit au nord',
      'tips': ['Laisse un passage'],
      'placements': [
        {'id': 'lit', 'x': 200, 'z': 100, 'rotation': 0, 'reason': 'dos au mur'},
        {'x': 1, 'z': 1},
      ],
    });
    expect(s.placements.keys, ['lit']);
    expect(s.reasons['lit'], 'dos au mur');
    expect(s.tips, ['Laisse un passage']);
  });

  test('une proposition qui sort de la pièce ou chevauche est corrigée', () {
    final wild = LayoutSuggestion(
      placements: {
        'lit': const Placement(9999, -50),
        'armoire': const Placement(9999, -50), // exactement au même endroit que le lit
        'inconnu': const Placement(10, 10),
      },
    );
    final fitted = wild.fitted(room, items);
    final all = [
      for (final i in items)
        if (fitted.placements.containsKey(i.id)) i.withPlacement(fitted.placements[i.id]),
    ];
    expect(fitted.placements.containsKey('inconnu'), isFalse);
    expect(all, hasLength(2));
    expect(LayoutEngine.isValid(room, all), isTrue);
  });

  group('contrôleur', () {
    test('« Agencer pour moi » place tout, valide, et enregistre', () {
      final saved = <List<PlanItem>>[];
      final c = PlannerController(room: room, items: items, onPersist: saved.add);
      c.autoArrange();
      expect(c.placed, hasLength(3));
      expect(LayoutEngine.isValid(room, c.items), isTrue);
      expect(saved, isNotEmpty);
      expect(c.notice, contains('aménagée'));
    });

    test('réagencer remplace une disposition existante sans chevauchement', () {
      final start = [for (final i in items) i.withPlacement(const Placement(200, 250))];
      final c = PlannerController(room: room, items: start);
      c.autoArrange();
      expect(LayoutEngine.isValid(room, c.items), isTrue);
    });

    test('l\'idée de l\'IA est proposée puis appliquée à la demande', () async {
      final answer = LayoutSuggestion(
        summary: 'ok',
        placements: {'lit': const Placement(200, 100), 'armoire': const Placement(60, 300, 90)},
      );
      final c = PlannerController(
        room: room,
        items: items,
        advisor: _Advisor(answer: answer),
      );
      await c.askAi();
      expect(c.aiBusy, isFalse);
      expect(c.suggestion, isNotNull);
      expect(c.placed, isEmpty, reason: 'rien ne bouge avant que l\'utilisateur accepte');
      c.acceptSuggestion();
      expect(c.suggestion, isNull);
      expect(c.placed.map((i) => i.id), unorderedEquals(['lit', 'armoire']));
    });

    test('si l\'IA est indisponible, on propose l\'agencement automatique', () async {
      final c = PlannerController(room: room, items: items, advisor: _Advisor(fail: true));
      await c.askAi();
      expect(c.suggestion, isNotNull);
      expect(c.suggestion!.placements, hasLength(3));
      expect(c.notice, contains('indisponible'));
    });

    test('ignorer l\'idée ne change rien', () async {
      final c = PlannerController(
        room: room,
        items: items,
        advisor: _Advisor(answer: LayoutSuggestion(placements: {'lit': const Placement(200, 100)})),
      );
      await c.askAi();
      c.dismissSuggestion();
      expect(c.suggestion, isNull);
      expect(c.placed, isEmpty);
    });
  });
}
