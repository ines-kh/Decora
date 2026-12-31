import 'package:decora/models/app_user.dart';
import 'package:decora/models/rental_demo.dart';
import 'package:decora/models/rental_item.dart';
import 'package:decora/repositories/impl/firestore_rental_repository.dart';
import 'package:decora/repositories/interfaces/auth_repository.dart';
import 'package:decora/services/cloudinary_service.dart';
import 'package:decora/viewmodels/seller_viewmodel.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

class _Auth implements AuthRepository {
  @override
  AppUser? get currentUser =>
      const AppUser(uid: 's1', email: 'v@x.test', displayName: 'Vendeur', role: UserRole.seller);
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  test('chaque type de fête a 4 ou 5 décors de démonstration', () {
    for (final party in PartyType.values) {
      final n = kDemoRentals.where((d) => d.party == party).length;
      expect(n, inInclusiveRange(4, 5), reason: party.label);
    }
    expect(kDemoRentals.length, 18);
  });

  test('les décors de démo ont un nom unique, un prix, un stock, une photo et un modèle 3D', () {
    expect(kDemoRentals.map((d) => d.name).toSet().length, kDemoRentals.length);
    for (final d in kDemoRentals) {
      expect(d.pricePerDay, greaterThan(0), reason: d.name);
      expect(d.stock, greaterThan(0), reason: d.name);
      expect(d.imageUrl, startsWith('https://'));
      expect(d.model3dUrl, endsWith('.glb'));
    }
  });

  test('les décors à louer n\'utilisent aucun modèle du catalogue des meubles à vendre', () {
    const catalogue = {
      'SheenChair',
      'ChairDamaskPurplegold',
      'GlamVelvetSofa',
      'SheenWoodLeatherSofa',
      'Lantern',
      'LightsPunctualLamp',
      'IridescenceLamp',
      'CommercialRefrigerator',
      'AntiqueCamera',
      'Fox',
      'GlassVaseFlowers',
      'GlassHurricaneCandleHolder',
      'AnisotropyBarnLamp',
      'SpecularSilkPouf',
      'ClearcoatWicker',
      'DiffuseTransmissionPlant',
      'IridescentDishWithOlives',
      'DiffuseTransmissionTeacup',
      'ToyCar',
      'BoomBox',
      'DragonAttenuation',
      'BarramundiFish',
      'Duck',
    };
    expect(kDemoRentals.where((d) => catalogue.contains(d.asset)), isEmpty);
  });

  test('les anciens décors de démo sont retirés au prochain ajout, sauf s\'ils sont réservés', () async {
    final db = FakeFirebaseFirestore();
    final seller = SellerViewModel(FirestoreRentalRepository(db: db), _Auth(), CloudinaryService());
    Future<void> legacy(String name, {int available = 5}) => db.collection('rentals').add({
      'sellerId': 's1',
      'sellerName': 'V',
      'name': name,
      'description': '',
      'party': 'mariage',
      'pricePerDay': 5,
      'totalStock': 5,
      'availableStock': available,
    });
    await legacy('Pouf en soie');
    await legacy('Lanterne de cérémonie', available: 3);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await seller.addDemoRentals();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final names = seller.rentals.map((r) => r.name).toSet();
    expect(names.contains('Pouf en soie'), isFalse);
    expect(names.contains('Lanterne de cérémonie'), isTrue, reason: 'elle a 2 exemplaires réservés');
    expect(seller.rentals.length, 19);
  });

  test('ajouter les décors de démo remplit le stock sans doublon', () async {
    final db = FakeFirebaseFirestore();
    final seller = SellerViewModel(FirestoreRentalRepository(db: db), _Auth(), CloudinaryService());
    expect(await seller.addDemoRentals(), isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(seller.rentals.length, 18);
    expect(seller.rentals.every((r) => r.model3dUrl != null && r.sellerId == 's1'), isTrue);
    expect(await seller.addDemoRentals(), isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(seller.rentals.length, 18, reason: 'deuxième appel : rien n\'est dupliqué');
  });
}
