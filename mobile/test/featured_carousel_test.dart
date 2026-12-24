import 'package:decora/models/app_user.dart';
import 'package:decora/models/catalog_item.dart';
import 'package:decora/repositories/interfaces/auth_repository.dart';
import 'package:decora/repositories/interfaces/catalog_repository.dart';
import 'package:decora/repositories/interfaces/item_repository.dart';
import 'package:decora/viewmodels/catalog_viewmodel.dart';
import 'package:decora/views/home/featured_carousel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

CatalogItem _item(int id, {String? image = 'https://exemple.test/x.jpg'}) => CatalogItem(
  id: id,
  name: 'Meuble $id',
  description: '',
  price: 100.0 * id,
  widthCm: 100,
  depthCm: 50,
  heightCm: 80,
  style: 'Moderne',
  imageUrl: image,
  categoryId: 1,
  category: 'Canapé',
);

class _Catalog implements CatalogRepository {
  _Catalog(this.list);
  final List<CatalogItem> list;

  @override
  Future<List<CatalogCategory>> categories() async => const [];
  @override
  Future<List<CatalogItem>> items({int? categoryId, String? query}) async => list;
}

class _Items implements ItemRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Auth implements AuthRepository {
  @override
  AppUser? get currentUser => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

  test('pickFeatured ignore les meubles sans photo et limite à 6', () {
    final items = [for (var i = 1; i <= 10; i++) _item(i), _item(11, image: null), _item(12, image: '')];
    final picked = pickFeatured(items, now: DateTime(2026));
    expect(picked.length, 6);
    expect(picked.every((i) => (i.imageUrl ?? '').isNotEmpty), isTrue);
  });

  test('pickFeatured change de meubles d\'un jour à l\'autre', () {
    final items = [for (var i = 1; i <= 10; i++) _item(i)];
    final today = pickFeatured(items, now: DateTime(2026, 1, 1));
    final tomorrow = pickFeatured(items, now: DateTime(2026, 1, 2));
    expect(today.first.id, isNot(tomorrow.first.id));
  });

  test('pickFeatured renvoie une liste vide sans catalogue', () {
    expect(pickFeatured(const []), isEmpty);
  });

  testWidgets('le carrousel affiche les meubles du catalogue', (tester) async {
    final vm = CatalogViewModel(_Catalog([_item(1), _item(2), _item(3)]), _Items(), _Auth());
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: vm,
        child: const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: FeaturedCarousel())),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Meubles du moment'), findsOneWidget);
    expect(find.textContaining('Meuble '), findsWidgets);
    expect(find.text('Nouveau'), findsWidgets);
  });

  testWidgets('sans catalogue fourni, le carrousel n\'affiche rien et ne plante pas', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: FeaturedCarousel())));
    expect(find.text('Meubles du moment'), findsNothing);
  });
}
