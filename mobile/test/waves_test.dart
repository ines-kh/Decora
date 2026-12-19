import 'package:decora/core/widgets/waves.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('les vagues couvrent tout l\'écran même avec un contenu court', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: WavesBackground(child: SingleChildScrollView(child: SizedBox(height: 100, width: 100))),
        ),
      ),
    );
    expect(tester.getSize(find.byType(WavesBackground)), const Size(400, 900));
  });
}
