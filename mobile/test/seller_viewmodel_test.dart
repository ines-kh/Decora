import 'package:decora/models/app_user.dart';
import 'package:decora/models/catalog_item.dart';
import 'package:decora/models/rental_item.dart';
import 'package:decora/repositories/impl/firestore_rental_repository.dart';
import 'package:decora/repositories/interfaces/auth_repository.dart';
import 'package:decora/repositories/interfaces/catalog_admin_repository.dart';
import 'package:decora/services/cloudinary_service.dart';
import 'package:decora/viewmodels/seller_viewmodel.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

class _Auth implements AuthRepository {
  @override
  AppUser? get currentUser =>
      const AppUser(uid: 's1', email: 'v@x.test', displayName: 'Déco & Fêtes', role: UserRole.seller);
  @override
  Stream<AppUser?> authStateChanges() => const Stream.empty();
  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    UserRole role = UserRole.client,
  }) async {}
  @override
  Future<void> signIn({required String email, required String password}) async {}
  @override
  Future<void> signInWithGoogle() async {}
  @override
  Future<void> sendPasswordResetEmail(String email) async {}
  @override
  Future<void> sendEmailVerification() async {}
  @override
  Future<bool> reloadAndCheckEmailVerified() async => true;
  @override
  Future<UserRole> fetchRole() async => UserRole.seller;
  @override
  Future<String?> getIdToken() async => null;
  @override
  Future<void> signOut() async {}
}

class _Admin implements CatalogAdminRepository {
  final calls = <String>[];
  @override
  Future<void> syncRole(UserRole role) async => calls.add('role:${role.name}');
  @override
  Future<CatalogItem> create(CatalogDraft draft) async {
    calls.add('create:${draft.name}');
    return CatalogItem.fromJson({'id': 1, 'name': draft.name});
  }

  @override
  Future<CatalogItem> update(int id, CatalogDraft draft) async {
    calls.add('update:$id');
    return CatalogItem.fromJson({'id': id, 'name': draft.name});
  }

  @override
  Future<void> updateStock(int id, int stock) async => calls.add('stock:$id=$stock');
  @override
  Future<void> delete(int id) async => calls.add('delete:$id');
}

void main() {
  late FakeFirebaseFirestore db;
  late SellerViewModel seller;

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

  setUp(() {
    db = FakeFirebaseFirestore();
    seller = SellerViewModel(FirestoreRentalRepository(db: db), _Auth(), CloudinaryService());
  });

  test('le vendeur ajoute un décor : tout le stock est disponible', () async {
    final ok = await seller.addRental(
      name: '  Arche florale ',
      description: 'Arche de mariage',
      party: PartyType.mariage,
      pricePerDay: 80,
      stock: 3,
    );
    await settle();
    expect(ok, isTrue);
    expect(seller.rentals.length, 1);
    final r = seller.rentals.first;
    expect(r.name, 'Arche florale', reason: 'les espaces sont retirés');
    expect(r.sellerId, 's1');
    expect(r.availableStock, 3);
  });

  test('les boutons + et − changent le stock, jamais sous les exemplaires réservés', () async {
    await seller.addRental(name: 'Chaises', description: '', party: PartyType.anniversaire, pricePerDay: 2, stock: 2);
    await settle();
    expect(await seller.changeStock(seller.rentals.first, 1), isTrue);
    await settle();
    expect(seller.rentals.first.totalStock, 3);

    // 2 exemplaires sortis : on ne peut plus descendre sous 2.
    await db.collection('rentals').doc(seller.rentals.first.id).update({'availableStock': 1});
    await settle();
    expect(await seller.changeStock(seller.rentals.first, -1), isTrue);
    await settle();
    expect(await seller.changeStock(seller.rentals.first, -1), isFalse);
    expect(seller.errorMessage, contains('déjà réservé'));
  });

  test('supprimer un décor sans réservation', () async {
    await seller.addRental(name: 'Ballons', description: '', party: PartyType.anniversaire, pricePerDay: 5, stock: 1);
    await settle();
    expect(await seller.deleteRental(seller.rentals.first), isTrue);
    await settle();
    expect(seller.rentals, isEmpty);
  });

  group('catalogue des meubles à vendre', () {
    const draft = CatalogDraft(
      categoryId: 1,
      name: 'Chaise',
      description: '',
      price: 100,
      widthCm: 50,
      depthCm: 50,
      heightCm: 90,
      style: 'Moderne',
      stock: 5,
    );

    test('chaque modification déclare d\'abord le rôle vendeur au serveur', () async {
      final admin = _Admin();
      final vm = SellerCatalogViewModel(admin, CloudinaryService());
      expect(await vm.create(draft), isTrue);
      expect(await vm.setStock(1, 8), isTrue);
      expect(admin.calls, ['role:seller', 'create:Chaise', 'role:seller', 'stock:1=8']);
    });

    test('un stock négatif est refusé sans appeler le serveur', () async {
      final admin = _Admin();
      final vm = SellerCatalogViewModel(admin, CloudinaryService());
      expect(await vm.setStock(1, -1), isFalse);
      expect(vm.errorMessage, contains('négatif'));
      expect(admin.calls, isEmpty);
    });
  });
}
