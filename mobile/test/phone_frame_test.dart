import 'package:decora/core/widgets/phone_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<double> _widthOfContent(WidgetTester tester, Size screen, {bool web = true}) async {
  tester.view.physicalSize = screen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: PhoneFrame(
        forceWeb: web,
        child: const Scaffold(body: SizedBox.expand(key: Key('contenu'))),
      ),
    ),
  );
  return tester.getSize(find.byKey(const Key('contenu'))).width;
}

void main() {
  testWidgets('sur un grand écran de navigateur, l\'application est limitée à la largeur d\'un téléphone', (
    tester,
  ) async {
    expect(await _widthOfContent(tester, const Size(1400, 900)), PhoneFrame.maxWidth);
  });

  testWidgets('sur une fenêtre étroite, elle occupe tout l\'écran', (tester) async {
    expect(await _widthOfContent(tester, const Size(400, 800)), 400);
  });

  testWidgets('hors navigateur, rien ne change même sur un grand écran', (tester) async {
    expect(await _widthOfContent(tester, const Size(1400, 900), web: false), 1400);
  });
}
