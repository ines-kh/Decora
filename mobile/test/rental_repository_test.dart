import 'package:decora/core/errors/app_exception.dart';
import 'package:decora/models/rental_item.dart';
import 'package:decora/models/reservation.dart';
import 'package:decora/repositories/impl/firestore_rental_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore db;
  late FirestoreRentalRepository repo;
  late String rentalId;

  Future<RentalItem> load() async => RentalItem.fromFirestore(await db.collection('rentals').doc(rentalId).get());

  Future<void> reserve(int quantity, {String client = 'c1'}) async => repo.reserve(
    rental: await load(),
    clientId: client,
    clientName: 'Client $client',
    quantity: quantity,
    days: 2,
    startDate: DateTime(2027, 6, 1),
  );

  Future<Reservation> firstReservation() async {
    final snap = await db.collection('reservations').get();
    return Reservation.fromFirestore(snap.docs.first);
  }

  setUp(() async {
    db = FakeFirebaseFirestore();
    repo = FirestoreRentalRepository(db: db);
    rentalId = await repo.add(
      RentalItem(
        id: '',
        sellerId: 's1',
        sellerName: 'Déco & Fêtes',
        name: 'Chaises dorées',
        description: '',
        party: PartyType.mariage,
        pricePerDay: 5,
        totalStock: 4,
        availableStock: 4,
        createdAt: DateTime(2027, 1, 1),
      ),
    );
  });

  test('réserver diminue le stock disponible et crée la réservation', () async {
    await reserve(3);
    expect((await load()).availableStock, 1);
    final res = await firstReservation();
    expect(res.quantity, 3);
    expect(res.total, 30, reason: '3 chaises × 2 jours × 5 DT');
    expect(res.status, ReservationStatus.active);
  });

  test('on ne peut pas réserver plus que le stock : rien n\'est écrit', () async {
    await reserve(3);
    await expectLater(reserve(2, client: 'c2'), throwsA(isA<AppException>()));
    expect((await load()).availableStock, 1, reason: 'le stock reste intact');
    expect((await db.collection('reservations').get()).docs.length, 1);
  });

  test('deux clients ne peuvent pas prendre le dernier exemplaire', () async {
    await reserve(3);
    await reserve(1, client: 'c2');
    expect((await load()).availableStock, 0);
    await expectLater(reserve(1, client: 'c3'), throwsA(isA<AppException>()));
    expect((await db.collection('reservations').get()).docs.length, 2);
  });

  test('annuler remet les exemplaires en stock, une seule fois', () async {
    await reserve(3);
    final res = await firstReservation();
    await repo.cancel(res);
    expect((await load()).availableStock, 4);
    expect((await firstReservation()).status, ReservationStatus.cancelled);
    await expectLater(repo.cancel(res), throwsA(isA<AppException>()), reason: 'déjà annulée');
    expect((await load()).availableStock, 4, reason: 'pas de double remise en stock');
  });

  test('le vendeur confirme le retour du matériel : le stock revient', () async {
    await reserve(2);
    await repo.markReturned(await firstReservation());
    expect((await load()).availableStock, 4);
    expect((await firstReservation()).status, ReservationStatus.returned);
  });

  test('le vendeur change le stock total sans toucher aux exemplaires réservés', () async {
    await reserve(3); // 1 disponible
    await repo.updateStock(rentalId, 6);
    final r = await load();
    expect(r.totalStock, 6);
    expect(r.availableStock, 3, reason: '6 au total − 3 réservés');
    await expectLater(repo.updateStock(rentalId, 2), throwsA(isA<AppException>()), reason: '3 sont réservés');
    expect((await load()).totalStock, 6);
  });

  test('on ne supprime pas un décor qui a des réservations en cours', () async {
    await reserve(1);
    await expectLater(repo.delete(rentalId), throwsA(isA<AppException>()));
    await repo.cancel(await firstReservation());
    await repo.delete(rentalId);
    expect((await db.collection('rentals').get()).docs, isEmpty);
  });

  test('chaque client ne voit que ses réservations, le vendeur voit les siennes', () async {
    await reserve(1, client: 'c1');
    await reserve(1, client: 'c2');
    expect((await repo.watchReservationsByClient('c1').first).length, 1);
    expect((await repo.watchReservationsBySeller('s1').first).length, 2);
    expect((await repo.watchReservationsBySeller('autre').first), isEmpty);
    expect((await repo.watchRentalsBySeller('s1').first).length, 1);
    expect((await repo.watchAll().first).length, 1);
  });
}
