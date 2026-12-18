import 'package:decora/models/app_user.dart';
import 'package:decora/models/catalog_item.dart';
import 'package:decora/models/furniture_item.dart';
import 'package:decora/models/room.dart';
import 'package:decora/repositories/interfaces/auth_repository.dart';
import 'package:decora/repositories/interfaces/catalog_repository.dart';
import 'package:decora/repositories/interfaces/item_repository.dart';
import 'package:decora/viewmodels/catalog_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

CatalogItem _item(int id, String name, String category) => CatalogItem(
      id: id,
      name: name,
      description: '',
      price: 100.0 * id,
      widthCm: 100,
      depthCm: 50,
      heightCm: 80,
      style: 'Moderne',
      categoryId: id,
      category: category,
      model3dUrl: 'https://exemple.test/$id.glb',
    );

class _Catalog implements CatalogRepository {
  bool fail = false;
  int? lastCategory;
  String? lastQuery;

  @override
  Future<List<CatalogCategory>> categories() async => const [CatalogCategory(id: 1, name: 'Canapé')];

  @override
  Future<List<CatalogItem>> items({int? categoryId, String? query}) async {
    if (fail) throw Exception('hors ligne');
    lastCategory = categoryId;
    lastQuery = query;
    return [_item(1, 'Canapé Velvet', 'Canapé'), _item(2, 'Objet bizarre', 'Truc inconnu')];
  }
}

class _Items implements ItemRepository {
  final List<FurnitureItem> added = [];

  @override
  Future<void> addItem(String uid, FurnitureItem item) async => added.add(item);
  @override
  Stream<List<FurnitureItem>> watchItems(String uid, String roomId) => const Stream.empty();
  @override
  Future<void> updateItem(String uid, FurnitureItem item) async {}
  @override
  Future<void> deleteItem(String uid, String roomId, String itemId) async {}
}

class _Auth implements AuthRepository {
  _Auth({this.user});
  final AppUser? user;

  @override
  AppUser? get currentUser => user;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _room = Room(
  id: 'r1',
  name: 'Salon',
  type: RoomType.values.first,
  widthCm: 400,
  lengthCm: 500,
  budget: 3000,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  const user = AppUser(uid: 'u1', email: 'a@b.c', displayName: 'A', emailVerified: true);

  test('charge les catégories et les meubles', () async {
    final vm = CatalogViewModel(_Catalog(), _Items(), _Auth(user: user));
    await vm.load();
    expect(vm.categories.single.name, 'Canapé');
    expect(vm.items.length, 2);
    expect(vm.loaded, isTrue);
  });

  test('transmet le filtre de catégorie et la recherche', () async {
    final repo = _Catalog();
    final vm = CatalogViewModel(repo, _Items(), _Auth(user: user));
    await vm.selectCategory(1);
    expect(repo.lastCategory, 1);
    await vm.search('  lampe ');
    expect(repo.lastQuery, 'lampe');
  });

  test('affiche une erreur si le serveur est injoignable', () async {
    final vm = CatalogViewModel(_Catalog()..fail = true, _Items(), _Auth(user: user));
    await vm.load();
    expect(vm.errorMessage, isNotNull);
    expect(vm.loaded, isFalse);
  });

  test('ajoute le meuble à la pièce en liste « À acheter »', () async {
    final items = _Items();
    final vm = CatalogViewModel(_Catalog(), items, _Auth(user: user));
    await vm.load();
    expect(await vm.addToRoom(vm.items.first, _room), isTrue);
    final added = items.added.single;
    expect(added.roomId, 'r1');
    expect(added.status, ItemStatus.wishlist);
    expect(added.catalogId, 1);
    expect(added.category, 'Canapé');
    expect(added.model3dUrl, endsWith('1.glb'));
  });

  test('catégorie inconnue devient « Autre »', () async {
    final items = _Items();
    final vm = CatalogViewModel(_Catalog(), items, _Auth(user: user));
    await vm.load();
    await vm.addToRoom(vm.items.last, _room);
    expect(items.added.single.category, 'Autre');
  });

  test('refuse l\'ajout si la session a expiré', () async {
    final items = _Items();
    final vm = CatalogViewModel(_Catalog(), items, _Auth());
    await vm.load();
    expect(await vm.addToRoom(vm.items.first, _room), isFalse);
    expect(items.added, isEmpty);
    expect(vm.errorMessage, contains('Session'));
  });
}
