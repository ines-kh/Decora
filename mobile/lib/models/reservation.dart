import 'package:cloud_firestore/cloud_firestore.dart';

enum ReservationStatus {
  active('En cours'),
  cancelled('Annulée'),
  returned('Rendue');

  final String label;
  const ReservationStatus(this.label);

  static ReservationStatus fromName(String? name) =>
      ReservationStatus.values.firstWhere((s) => s.name == name, orElse: () => ReservationStatus.active);
}

/// Réservation d'un décor par un client (collection reservations).
class Reservation {
  final String id;
  final String rentalId;
  final String rentalName;
  final String? rentalImageUrl;
  final String sellerId;
  final String clientId;
  final String clientName;
  final int quantity;
  final int days;
  final DateTime startDate;
  final double pricePerDay;
  final ReservationStatus status;
  final DateTime createdAt;

  const Reservation({
    required this.id,
    required this.rentalId,
    required this.rentalName,
    this.rentalImageUrl,
    required this.sellerId,
    required this.clientId,
    required this.clientName,
    required this.quantity,
    required this.days,
    required this.startDate,
    required this.pricePerDay,
    this.status = ReservationStatus.active,
    required this.createdAt,
  });

  /// Prix total : exemplaires × jours × prix par jour.
  static double computeTotal({required double pricePerDay, required int quantity, required int days}) =>
      pricePerDay * quantity * days;

  double get total => computeTotal(pricePerDay: pricePerDay, quantity: quantity, days: days);

  DateTime get endDate => startDate.add(Duration(days: days));

  bool get isActive => status == ReservationStatus.active;

  Map<String, dynamic> toMap() => {
    'rentalId': rentalId,
    'rentalName': rentalName,
    'rentalImageUrl': rentalImageUrl,
    'sellerId': sellerId,
    'clientId': clientId,
    'clientName': clientName,
    'quantity': quantity,
    'days': days,
    'startDate': Timestamp.fromDate(startDate),
    'pricePerDay': pricePerDay,
    'total': total,
    'status': status.name,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  factory Reservation.fromMap(String id, Map<String, dynamic> m) => Reservation(
    id: id,
    rentalId: m['rentalId'] as String? ?? '',
    rentalName: m['rentalName'] as String? ?? '',
    rentalImageUrl: m['rentalImageUrl'] as String?,
    sellerId: m['sellerId'] as String? ?? '',
    clientId: m['clientId'] as String? ?? '',
    clientName: m['clientName'] as String? ?? '',
    quantity: (m['quantity'] as num?)?.toInt() ?? 1,
    days: (m['days'] as num?)?.toInt() ?? 1,
    startDate: (m['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
    pricePerDay: (m['pricePerDay'] as num?)?.toDouble() ?? 0,
    status: ReservationStatus.fromName(m['status'] as String?),
    createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );

  factory Reservation.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Reservation.fromMap(doc.id, doc.data() ?? {});
}
