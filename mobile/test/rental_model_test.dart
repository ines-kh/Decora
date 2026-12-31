import 'package:decora/models/app_user.dart';
import 'package:decora/models/catalog_item.dart';
import 'package:decora/models/rental_item.dart';
import 'package:decora/models/reservation.dart';
import 'package:flutter_test/flutter_test.dart';

RentalItem _rental({int total = 5, int available = 5, double price = 40}) => RentalItem(
  id: 'r1',
  sellerId: 's1',
  sellerName: 'Déco & Fêtes',
  name: 'Arche florale',
  description: '',
  party: PartyType.mariage,
  pricePerDay: price,
  totalStock: total,
  availableStock: available,
  createdAt: DateTime(2027, 1, 1),
);

void main() {
  group('rôle du compte', () {
    test('un rôle inconnu ou absent donne « client »', () {
      expect(UserRole.fromName(null), UserRole.client);
      expect(UserRole.fromName('admin'), UserRole.client);
      expect(UserRole.fromName('seller'), UserRole.seller);
    });

    test('le profil lu dans Firestore garde son rôle', () {
      final user = AppUser.fromMap({'uid': 'u1', 'email': 'a@b.c', 'displayName': 'Ines', 'role': 'seller'});
      expect(user.role.isSeller, isTrue);
      expect(user.copyWith(displayName: 'Autre').role, UserRole.seller);
      expect(AppUser.fromMap({'uid': 'u2'}).role, UserRole.client, reason: 'anciens comptes sans rôle');
    });
  });

  group('réservation', () {
    test('une réservation valide ne renvoie pas d\'erreur', () {
      expect(_rental().reservationError(quantity: 2, days: 3), isNull);
    });

    test('on ne peut pas réserver plus que le stock disponible', () {
      final r = _rental(available: 2);
      expect(r.reservationError(quantity: 3, days: 1), contains('Il ne reste que 2'));
    });

    test('un décor entièrement réservé est refusé', () {
      expect(_rental(available: 0).reservationError(quantity: 1, days: 1), contains('entièrement réservé'));
    });

    test('la durée doit rester entre 1 et 14 jours', () {
      expect(_rental().reservationError(quantity: 1, days: 0), isNotNull);
      expect(_rental().reservationError(quantity: 1, days: RentalItem.maxDays + 1), isNotNull);
      expect(_rental().reservationError(quantity: 0, days: 2), isNotNull);
    });

    test('le prix total = exemplaires × jours × prix par jour', () {
      expect(Reservation.computeTotal(pricePerDay: 40, quantity: 2, days: 3), 240);
    });

    test('la date de fin est la date de début plus la durée', () {
      final r = Reservation(
        id: '1',
        rentalId: 'r1',
        rentalName: 'Arche',
        sellerId: 's',
        clientId: 'c',
        clientName: 'Client',
        quantity: 1,
        days: 3,
        startDate: DateTime(2027, 6, 10),
        pricePerDay: 10,
        createdAt: DateTime(2027, 1, 1),
      );
      expect(r.endDate, DateTime(2027, 6, 13));
      expect(r.isActive, isTrue);
      expect(r.total, 30);
    });
  });

  group('stock du vendeur', () {
    test('on ne peut pas descendre sous le nombre d\'exemplaires réservés', () {
      final r = _rental(total: 5, available: 2); // 3 réservés
      expect(r.reserved, 3);
      expect(r.stockError(2), contains('déjà réservé'));
      expect(r.stockError(3), isNull);
      expect(r.stockError(-1), isNotNull);
    });
  });

  test('le stock du catalogue vient de l\'API et « 0 » veut dire épuisé', () {
    CatalogItem fromJson(Map<String, dynamic> extra) =>
        CatalogItem.fromJson({'id': 1, 'name': 'Chaise', 'price': '189.00', ...extra});
    expect(fromJson({'stock': 4}).stock, 4);
    expect(fromJson({'stock': 4}).inStock, isTrue);
    expect(fromJson({'stock': 0}).inStock, isFalse);
  });
}
