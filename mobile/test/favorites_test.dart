import 'dart:async';

import 'package:decora/inspiration/inspirations.dart';
import 'package:decora/viewmodels/favorites_viewmodel.dart';
import 'package:decora/views/inspiration/inspiration_detail_screen.dart';
import 'package:decora/views/inspiration/inspirations_screen.dart';
import 'package:decora/repositories/interfaces/auth_repository.dart';
import 'package:decora/repositories/interfaces/favorites_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _Favorites implements FavoritesRepository {
  final ids = <String>{};
  final _changes = StreamController<Set<String>>.broadcast();

  @override
  Stream<Set<String>> watch(String uid) => _changes.stream;

  @override
  Future<void> setFavorite(String uid, String id, bool favorite) async {
    favorite ? ids.add(id) : ids.remove(id);
    _changes.add({...ids});
  }
}

class _Auth implements AuthRepository {
  @override
  dynamic noSuchMethod(Invocation i) => i.memberName == #currentUser ? null : super.noSuchMethod(i);
}

void main() {
  testWidgets('le filtre Favoris n\'affiche que les exemples aimés', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider<FavoritesViewModel?>(
        create: (_) => FavoritesViewModel(_Favorites(), _Auth()),
        child: const MaterialApp(home: InspirationsScreen(initial: InspirationCategory.salon)),
      ),
    );
    expect(find.text('Salon chaleureux'), findsOneWidget);
    expect(find.text('Chambre cosy orange'), findsNothing);
    await tester.tap(find.text('❤️ Favoris'));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Aucun favori'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('« Ajouter à mes pièces » recopie l\'exemple affiché', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Inspiration? copied;
    await tester.pumpWidget(
      MaterialApp(
        home: InspirationDetailScreen(inspiration: kInspirations.first, onCopy: (s) async => copied = s),
      ),
    );
    await tester.tap(find.text('Ajouter à mes pièces'));
    await tester.pump(const Duration(seconds: 1));
    expect(copied?.id, kInspirations.first.id);
    await tester.pump(const Duration(seconds: 10));
  });
}
