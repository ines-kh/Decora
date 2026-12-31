import 'package:decora/core/widgets/app_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('le menu du vendeur affiche le logo, ses pages, ses pastilles et la déconnexion', (tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final selected = <int>[];
    var loggedOut = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppDrawer(
            name: 'Vendeur Test',
            email: 'vendeur@exemple.test',
            verified: true,
            currentIndex: 0,
            pages: kSellerNavPages,
            pills: const [
              DrawerPill(icon: Icons.storefront_rounded, text: 'Vendeur', color: Colors.green),
              DrawerPill(icon: Icons.celebration_rounded, text: '18 décors', color: Colors.orange),
            ],
            onSelect: selected.add,
            onLogout: () => loggedOut = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Decora'), findsOneWidget, reason: 'logo de l\'application');
    for (final page in kSellerNavPages) {
      expect(find.text(page.label), findsOneWidget);
    }
    expect(find.text('Meubles à explorer en 3D'), findsNothing, reason: 'pas les pages du client');
    expect(find.text('18 décors'), findsOneWidget);

    await tester.tap(find.text('Réservations'));
    expect(selected, [1]);
    await tester.tap(find.text('Se déconnecter'));
    expect(loggedOut, isTrue);
  });
}
