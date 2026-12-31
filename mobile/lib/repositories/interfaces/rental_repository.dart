import '../../models/rental_item.dart';
import '../../models/reservation.dart';

/// Location de décors de fête : stock du vendeur et réservations des clients.
abstract class RentalRepository {
  /// Tous les décors (vue du client), en temps réel.
  Stream<List<RentalItem>> watchAll();

  /// Les décors d'un vendeur (vue du vendeur), en temps réel.
  Stream<List<RentalItem>> watchRentalsBySeller(String sellerId);

  Future<String> add(RentalItem item);

  /// Modifie la fiche (nom, description, fête, prix, photo). Le stock se change avec [updateStock].
  Future<void> update(RentalItem item);

  /// Fixe le stock total en gardant le nombre d'exemplaires déjà réservés (transaction).
  Future<void> updateStock(String rentalId, int newTotal);

  Future<void> delete(String rentalId);

  /// Réserve des exemplaires : vérifie le stock, le diminue et crée la réservation en une seule transaction.
  Future<void> reserve({
    required RentalItem rental,
    required String clientId,
    required String clientName,
    required int quantity,
    required int days,
    required DateTime startDate,
  });

  /// Annulation par le client : remet les exemplaires en stock (transaction).
  Future<void> cancel(Reservation reservation);

  /// Retour du matériel confirmé par le vendeur : remet les exemplaires en stock (transaction).
  Future<void> markReturned(Reservation reservation);

  Stream<List<Reservation>> watchReservationsByClient(String clientId);

  Stream<List<Reservation>> watchReservationsBySeller(String sellerId);
}
