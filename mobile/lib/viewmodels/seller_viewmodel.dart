import 'dart:async';

import 'package:cross_file/cross_file.dart';

import '../core/errors/app_exception.dart';
import '../models/app_user.dart';
import '../models/rental_demo.dart';
import '../models/rental_item.dart';
import '../models/reservation.dart';
import '../repositories/interfaces/auth_repository.dart';
import '../repositories/interfaces/catalog_admin_repository.dart';
import '../repositories/interfaces/rental_repository.dart';
import '../services/cloudinary_service.dart';
import 'base_viewmodel.dart';

/// Côté vendeur : stock des décors à louer et réservations reçues.
class SellerViewModel extends BaseViewModel {
  final RentalRepository _repo;
  final AuthRepository _auth;
  final CloudinaryService _cloudinary;
  StreamSubscription<List<RentalItem>>? _rentalsSub;
  StreamSubscription<List<Reservation>>? _reservationsSub;

  SellerViewModel(this._repo, this._auth, this._cloudinary) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    _rentalsSub = _repo
        .watchRentalsBySeller(uid)
        .listen(
          (list) {
            rentals = list;
            loaded = true;
            safeNotify();
          },
          onError: (Object _) {
            loaded = true;
            safeNotify();
          },
        );
    _reservationsSub = _watchReservations(uid);
  }

  StreamSubscription<List<Reservation>> _watchReservations(String uid) =>
      _repo.watchReservationsBySeller(uid).listen((list) {
        reservations = list;
        safeNotify();
      }, onError: (Object _) {});

  List<RentalItem> rentals = [];
  List<Reservation> reservations = [];
  bool loaded = false;

  String get sellerName {
    final user = _auth.currentUser;
    if (user == null) return '';
    return user.displayName.isNotEmpty ? user.displayName : user.email;
  }

  List<Reservation> get activeReservations => reservations.where((r) => r.isActive).toList();

  /// Exemplaires actuellement sortis (réservés) tous décors confondus.
  int get itemsOut => rentals.fold(0, (sum, r) => sum + r.reserved);

  Future<String?> _upload(XFile? photo) async {
    if (photo == null) return null;
    return _cloudinary.uploadImage(photo, folder: 'decora/rentals');
  }

  Future<bool> addRental({
    required String name,
    required String description,
    required PartyType party,
    required double pricePerDay,
    required int stock,
    XFile? photo,
  }) {
    return runBusy(() async {
      final uid = _auth.currentUser?.uid;
      if (uid == null) throw const AppException('Session expirée, reconnecte-toi.');
      final url = await _upload(photo);
      await _repo.add(
        RentalItem(
          id: '',
          sellerId: uid,
          sellerName: sellerName,
          name: name.trim(),
          description: description.trim(),
          party: party,
          pricePerDay: pricePerDay,
          totalStock: stock,
          availableStock: stock,
          imageUrl: url,
          createdAt: DateTime.now(),
        ),
      );
    });
  }

  Future<bool> editRental(
    RentalItem rental, {
    required String name,
    required String description,
    required PartyType party,
    required double pricePerDay,
    required int stock,
    XFile? photo,
  }) {
    return runBusy(() async {
      final url = await _upload(photo);
      await _repo.update(
        rental.copyWith(
          name: name.trim(),
          description: description.trim(),
          party: party,
          pricePerDay: pricePerDay,
          imageUrl: url ?? rental.imageUrl,
        ),
      );
      if (stock != rental.totalStock) await _repo.updateStock(rental.id, stock);
    });
  }

  /// Boutons + / − du stock.
  Future<bool> changeStock(RentalItem rental, int delta) {
    final next = rental.totalStock + delta;
    final error = rental.stockError(next);
    if (error != null) {
      setError(error);
      return Future.value(false);
    }
    return runBusy(() => _repo.updateStock(rental.id, next));
  }

  /// Ajoute à son stock les décors de démonstration qu'il n'a pas encore (nom identique = déjà là)
  /// et retire les anciens décors de démo.
  Future<bool> addDemoRentals() {
    return runBusy(() async {
      final uid = _auth.currentUser?.uid;
      if (uid == null) throw const AppException('Session expirée, reconnecte-toi.');
      // Retire d'abord les anciens décors de démo (modèles du catalogue des meubles), sauf s'ils sont réservés.
      for (final old in rentals.where((r) => kLegacyDemoNames.contains(r.name) && r.reserved == 0)) {
        await _repo.delete(old.id);
      }
      final existing = rentals.map((r) => r.name).toSet();
      for (final d in kDemoRentals.where((d) => !existing.contains(d.name))) {
        await _repo.add(
          RentalItem(
            id: '',
            sellerId: uid,
            sellerName: sellerName,
            name: d.name,
            description: d.description,
            party: d.party,
            pricePerDay: d.pricePerDay,
            totalStock: d.stock,
            availableStock: d.stock,
            imageUrl: d.imageUrl,
            model3dUrl: d.model3dUrl,
            createdAt: DateTime.now(),
          ),
        );
      }
    });
  }

  Future<bool> deleteRental(RentalItem rental) => runBusy(() => _repo.delete(rental.id));

  Future<bool> markReturned(Reservation reservation) => runBusy(() => _repo.markReturned(reservation));

  @override
  void dispose() {
    _rentalsSub?.cancel();
    _reservationsSub?.cancel();
    super.dispose();
  }
}

/// Côté vendeur : stock et fiches du catalogue des meubles à vendre.
class SellerCatalogViewModel extends BaseViewModel {
  final CatalogAdminRepository _admin;
  final CloudinaryService _cloudinary;

  SellerCatalogViewModel(this._admin, this._cloudinary);

  /// Dit au serveur que ce compte est un vendeur (nécessaire pour modifier le catalogue).
  Future<void> declareRole() async {
    try {
      await _admin.syncRole(UserRole.seller);
    } catch (_) {
      // Hors connexion : l'appel sera refait à la prochaine modification.
    }
  }

  Future<bool> create(CatalogDraft draft, {XFile? photo}) => runBusy(() async {
    await declareRole();
    final url = photo == null ? draft.imageUrl : await _cloudinary.uploadImage(photo, folder: 'decora/catalog');
    await _admin.create(draft.withImage(url));
  });

  Future<bool> update(int id, CatalogDraft draft, {XFile? photo}) => runBusy(() async {
    await declareRole();
    final url = photo == null ? draft.imageUrl : await _cloudinary.uploadImage(photo, folder: 'decora/catalog');
    await _admin.update(id, draft.withImage(url));
  });

  Future<bool> setStock(int id, int stock) {
    if (stock < 0) {
      setError('Le stock ne peut pas être négatif.');
      return Future.value(false);
    }
    return runBusy(() async {
      await declareRole();
      await _admin.updateStock(id, stock);
    });
  }

  Future<bool> delete(int id) => runBusy(() async {
    await declareRole();
    await _admin.delete(id);
  });
}
