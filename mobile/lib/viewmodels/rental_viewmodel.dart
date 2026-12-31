import 'dart:async';

import '../core/errors/app_exception.dart';
import '../models/rental_item.dart';
import '../models/reservation.dart';
import '../repositories/interfaces/auth_repository.dart';
import '../repositories/interfaces/rental_repository.dart';
import 'base_viewmodel.dart';

/// Côté client : décors de fête à louer et mes réservations.
class RentalViewModel extends BaseViewModel {
  final RentalRepository _repo;
  final AuthRepository _auth;
  StreamSubscription<List<RentalItem>>? _rentalsSub;
  StreamSubscription<List<Reservation>>? _reservationsSub;

  RentalViewModel(this._repo, this._auth) {
    final uid = _auth.currentUser?.uid;
    _rentalsSub = _repo.watchAll().listen(
      (list) {
        _all = list;
        loaded = true;
        safeNotify();
      },
      onError: (Object e) {
        loadError = AppException.from(e).message;
        loaded = true;
        safeNotify();
      },
    );
    if (uid != null) {
      _reservationsSub = _repo.watchReservationsByClient(uid).listen((list) {
        reservations = list;
        safeNotify();
      }, onError: (Object _) {});
    }
  }

  List<RentalItem> _all = [];
  List<Reservation> reservations = [];
  PartyType? party;
  String query = '';
  bool loaded = false;
  String? loadError;

  /// Décors filtrés par type de fête et par recherche.
  List<RentalItem> get items {
    final q = query.trim().toLowerCase();
    return _all
        .where((r) => party == null || r.party == party)
        .where((r) => q.isEmpty || r.name.toLowerCase().contains(q) || r.description.toLowerCase().contains(q))
        .toList();
  }

  RentalItem? byId(String id) {
    for (final r in _all) {
      if (r.id == id) return r;
    }
    return null;
  }

  List<Reservation> get activeReservations => reservations.where((r) => r.isActive).toList();

  void selectParty(PartyType? value) {
    party = value;
    safeNotify();
  }

  void search(String value) {
    query = value;
    safeNotify();
  }

  /// Réserve [quantity] exemplaires pour [days] jours à partir de [start].
  Future<bool> reserve(RentalItem rental, {required int quantity, required int days, required DateTime start}) {
    return runBusy(() async {
      final user = _auth.currentUser;
      if (user == null) throw const AppException('Session expirée, reconnecte-toi.');
      final error = rental.reservationError(quantity: quantity, days: days);
      if (error != null) throw AppException(error);
      await _repo.reserve(
        rental: rental,
        clientId: user.uid,
        clientName: user.displayName.isNotEmpty ? user.displayName : user.email,
        quantity: quantity,
        days: days,
        startDate: DateTime(start.year, start.month, start.day),
      );
    });
  }

  Future<bool> cancel(Reservation reservation) => runBusy(() => _repo.cancel(reservation));

  @override
  void dispose() {
    _rentalsSub?.cancel();
    _reservationsSub?.cancel();
    super.dispose();
  }
}
