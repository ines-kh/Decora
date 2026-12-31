import 'dart:async';

import 'package:decora/models/app_user.dart';
import 'package:decora/models/rental_item.dart';
import 'package:decora/models/reservation.dart';
import 'package:decora/repositories/interfaces/auth_repository.dart';
import 'package:decora/repositories/interfaces/rental_repository.dart';
import 'package:decora/viewmodels/rental_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

RentalItem _rental(String id, String name, PartyType party, {int available = 3}) => RentalItem(
  id: id,
  sellerId: 's1',
  sellerName: 'Vendeur',
  name: name,
  description: 'décor $name',
  party: party,
  pricePerDay: 20,
  totalStock: 3,
  availableStock: available,
  createdAt: DateTime(2027, 1, 1),
);

class _Auth implements AuthRepository {
  @override
  AppUser? get currentUser => const AppUser(uid: 'c1', email: 'c@x.test', displayName: 'Cléa');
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
  Future<UserRole> fetchRole() async => UserRole.client;
  @override
  Future<String?> getIdToken() async => null;
  @override
  Future<void> signOut() async {}
}

class _Repo implements RentalRepository {
  final items = StreamController<List<RentalItem>>.broadcast();
  final reservations = StreamController<List<Reservation>>.broadcast();
  final reserved = <int>[];
  Object? failWith;

  @override
  Stream<List<RentalItem>> watchAll() => items.stream;
  @override
  Stream<List<RentalItem>> watchRentalsBySeller(String sellerId) => const Stream.empty();
  @override
  Stream<List<Reservation>> watchReservationsByClient(String clientId) => reservations.stream;
  @override
  Stream<List<Reservation>> watchReservationsBySeller(String sellerId) => const Stream.empty();
  @override
  Future<String> add(RentalItem item) async => 'id';
  @override
  Future<void> update(RentalItem item) async {}
  @override
  Future<void> updateStock(String rentalId, int newTotal) async {}
  @override
  Future<void> delete(String rentalId) async {}
  @override
  Future<void> reserve({
    required RentalItem rental,
    required String clientId,
    required String clientName,
    required int quantity,
    required int days,
    required DateTime startDate,
  }) async {
    if (failWith != null) throw failWith!;
    reserved.add(quantity);
  }

  @override
  Future<void> cancel(Reservation reservation) async {}
  @override
  Future<void> markReturned(Reservation reservation) async {}
}

void main() {
  late _Repo repo;
  late RentalViewModel vm;

  setUp(() async {
    repo = _Repo();
    vm = RentalViewModel(repo, _Auth());
    repo.items.add([
      _rental('1', 'Arche florale', PartyType.mariage),
      _rental('2', 'Ballons dorés', PartyType.anniversaire),
      _rental('3', 'Bougeoirs', PartyType.fiancailles, available: 0),
    ]);
    await Future<void>.delayed(Duration.zero);
  });

  test('la liste se remplit en temps réel', () {
    expect(vm.loaded, isTrue);
    expect(vm.items.length, 3);
    expect(vm.byId('2')?.name, 'Ballons dorés');
  });

  test('le filtre par type de fête et la recherche', () {
    vm.selectParty(PartyType.mariage);
    expect(vm.items.map((r) => r.name), ['Arche florale']);
    vm.selectParty(null);
    vm.search('ballons');
    expect(vm.items.map((r) => r.name), ['Ballons dorés']);
    vm.search('inconnu');
    expect(vm.items, isEmpty);
  });

  test('réserver appelle le dépôt avec la quantité choisie', () async {
    final ok = await vm.reserve(vm.byId('1')!, quantity: 2, days: 3, start: DateTime(2027, 6, 1));
    expect(ok, isTrue);
    expect(repo.reserved, [2]);
  });

  test('trop d\'exemplaires : message clair, rien n\'est envoyé', () async {
    final ok = await vm.reserve(vm.byId('1')!, quantity: 9, days: 1, start: DateTime(2027, 6, 1));
    expect(ok, isFalse);
    expect(vm.errorMessage, contains('Il ne reste que 3'));
    expect(repo.reserved, isEmpty);
  });

  test('un décor entièrement réservé ne peut pas être réservé', () async {
    final ok = await vm.reserve(vm.byId('3')!, quantity: 1, days: 1, start: DateTime(2027, 6, 1));
    expect(ok, isFalse);
    expect(vm.errorMessage, contains('entièrement réservé'));
  });

  test('une erreur du serveur est montrée sans planter', () async {
    repo.failWith = Exception('hors connexion');
    final ok = await vm.reserve(vm.byId('1')!, quantity: 1, days: 1, start: DateTime(2027, 6, 1));
    expect(ok, isFalse);
    expect(vm.errorMessage, isNotNull);
  });
}
