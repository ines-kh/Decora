import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/errors/app_exception.dart';
import '../../models/rental_item.dart';
import '../../models/reservation.dart';
import '../interfaces/rental_repository.dart';

class FirestoreRentalRepository implements RentalRepository {
  final FirebaseFirestore _db;

  FirestoreRentalRepository({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _rentals => _db.collection('rentals');
  CollectionReference<Map<String, dynamic>> get _reservations => _db.collection('reservations');

  /// Plus récent d'abord (tri côté application : évite un index Firestore composite).
  static List<T> _newestFirst<T>(Iterable<T> list, DateTime Function(T) date) =>
      list.toList()..sort((a, b) => date(b).compareTo(date(a)));

  @override
  Stream<List<RentalItem>> watchAll() =>
      _rentals.snapshots().map((s) => _newestFirst(s.docs.map(RentalItem.fromFirestore), (r) => r.createdAt));

  @override
  Stream<List<RentalItem>> watchRentalsBySeller(String sellerId) => _rentals
      .where('sellerId', isEqualTo: sellerId)
      .snapshots()
      .map((s) => _newestFirst(s.docs.map(RentalItem.fromFirestore), (r) => r.createdAt));

  @override
  Future<String> add(RentalItem item) async {
    try {
      return (await _rentals.add(item.toMap())).id;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> update(RentalItem item) async {
    try {
      await _rentals.doc(item.id).update({
        'name': item.name,
        'description': item.description,
        'party': item.party.name,
        'pricePerDay': item.pricePerDay,
        'imageUrl': item.imageUrl,
      });
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> updateStock(String rentalId, int newTotal) async {
    try {
      await _db.runTransaction((tx) async {
        final ref = _rentals.doc(rentalId);
        final snap = await tx.get(ref);
        if (!snap.exists) throw const AppException('Ce décor n\'existe plus.');
        final current = RentalItem.fromFirestore(snap);
        final error = current.stockError(newTotal);
        if (error != null) throw AppException(error);
        tx.update(ref, {'totalStock': newTotal, 'availableStock': newTotal - current.reserved});
      });
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> delete(String rentalId) async {
    try {
      final snap = await _rentals.doc(rentalId).get();
      if (snap.exists && RentalItem.fromFirestore(snap).reserved > 0) {
        throw const AppException('Des réservations sont en cours : attends le retour du matériel.');
      }
      await _rentals.doc(rentalId).delete();
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> reserve({
    required RentalItem rental,
    required String clientId,
    required String clientName,
    required int quantity,
    required int days,
    required DateTime startDate,
  }) async {
    try {
      await _db.runTransaction((tx) async {
        final ref = _rentals.doc(rental.id);
        final snap = await tx.get(ref);
        if (!snap.exists) throw const AppException('Ce décor n\'existe plus.');
        // On relit le stock dans la transaction : un autre client a pu réserver entre-temps.
        final current = RentalItem.fromFirestore(snap);
        final error = current.reservationError(quantity: quantity, days: days);
        if (error != null) throw AppException(error);
        tx.update(ref, {'availableStock': current.availableStock - quantity});
        tx.set(
          _reservations.doc(),
          Reservation(
            id: '',
            rentalId: current.id,
            rentalName: current.name,
            rentalImageUrl: current.imageUrl,
            sellerId: current.sellerId,
            clientId: clientId,
            clientName: clientName,
            quantity: quantity,
            days: days,
            startDate: startDate,
            pricePerDay: current.pricePerDay,
            createdAt: DateTime.now(),
          ).toMap(),
        );
      });
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> cancel(Reservation reservation) => _release(reservation, ReservationStatus.cancelled);

  @override
  Future<void> markReturned(Reservation reservation) => _release(reservation, ReservationStatus.returned);

  /// Termine une réservation en cours et remet ses exemplaires en stock.
  Future<void> _release(Reservation reservation, ReservationStatus newStatus) async {
    try {
      await _db.runTransaction((tx) async {
        final resRef = _reservations.doc(reservation.id);
        final rentalRef = _rentals.doc(reservation.rentalId);
        // Toutes les lectures avant les écritures.
        final resSnap = await tx.get(resRef);
        final rentalSnap = await tx.get(rentalRef);
        if (!resSnap.exists) throw const AppException('Réservation introuvable.');
        final current = Reservation.fromFirestore(resSnap);
        if (!current.isActive) throw AppException('Cette réservation est déjà ${current.status.label.toLowerCase()}.');
        if (rentalSnap.exists) {
          final rental = RentalItem.fromFirestore(rentalSnap);
          final restored = (rental.availableStock + current.quantity).clamp(0, rental.totalStock);
          tx.update(rentalRef, {'availableStock': restored});
        }
        tx.update(resRef, {'status': newStatus.name});
      });
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Stream<List<Reservation>> watchReservationsByClient(String clientId) => _reservations
      .where('clientId', isEqualTo: clientId)
      .snapshots()
      .map((s) => _newestFirst(s.docs.map(Reservation.fromFirestore), (r) => r.createdAt));

  @override
  Stream<List<Reservation>> watchReservationsBySeller(String sellerId) => _reservations
      .where('sellerId', isEqualTo: sellerId)
      .snapshots()
      .map((s) => _newestFirst(s.docs.map(Reservation.fromFirestore), (r) => r.createdAt));
}
