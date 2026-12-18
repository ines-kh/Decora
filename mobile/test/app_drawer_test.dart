import 'package:decora/core/widgets/app_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Écran minimal : une barre avec le bouton menu et le menu latéral à gauche.
class _Harness extends StatefulWidget {
  final List<int> selected;
  final List<String> events;
  const _Harness({required this.selected, required this.events});

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  final _key = GlobalKey<ScaffoldState>();
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: HomeShellScope(
        index: _index,
        select: (i) => setState(() => _index = i),
        openMenu: () => _key.currentState?.openDrawer(),
        child: Scaffold(
          key: _key,
          appBar: AppBar(title: const Text('Test'), leading: const AppMenuButton(), leadingWidth: 64),
          drawer: AppDrawer(
            name: 'Ines Khalifa',
            email: 'ines@exemple.test',
            verified: true,
            roomCount: 2,
            totalBudget: 6500,
            currentIndex: _index,
            onSelect: (i) {
              widget.selected.add(i);
              setState(() => _index = i);
            },
            onLogout: () => widget.events.add('logout'),
          ),
          body: Text('page $_index'),
        ),
      ),
    );
  }
}

Future<void> _open(WidgetTester tester, List<int> selected, List<String> events) async {
  await initializeDateFormatting('fr_FR');
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_Harness(selected: selected, events: events));
  await tester.tap(find.byTooltip('Menu'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('le bouton menu ouvre le menu à gauche de l\'écran', (tester) async {
    await _open(tester, [], []);
    final rect = tester.getRect(find.byType(Drawer));
    expect(rect.left, closeTo(0, 1), reason: 'le menu est collé au bord gauche');
    expect(rect.right, lessThan(450), reason: 'il ne couvre pas tout l\'écran');
  });

  testWidgets('affiche les 5 pages, le profil et les statistiques', (tester) async {
    await _open(tester, [], []);
    for (final label in ['Pièces', 'Catalogue', 'Assistant', 'Jeu', 'Profil']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text('Ines Khalifa'), findsOneWidget);
    expect(find.text('Email vérifié'), findsOneWidget);
    expect(find.text('2 pièces'), findsOneWidget);
    expect(find.textContaining('6'), findsWidgets);
  });

  testWidgets('choisir une page appelle onSelect avec son numéro', (tester) async {
    final selected = <int>[];
    await _open(tester, selected, []);
    await tester.tap(find.text('Assistant'));
    await tester.pumpAndSettle();
    expect(selected, [2]);
    expect(find.text('page 2'), findsOneWidget);
  });

  testWidgets('le bouton de déconnexion prévient l\'application', (tester) async {
    final events = <String>[];
    await _open(tester, [], events);
    await tester.tap(find.text('Se déconnecter'));
    await tester.pump();
    expect(events, ['logout']);
  });

  testWidgets('sans conteneur à onglets, le bouton menu ne s\'affiche pas', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(appBar: AppBar(leading: const AppMenuButton())),
      ),
    );
    expect(find.byTooltip('Menu'), findsNothing);
  });
}
