import 'package:cloud_firestore/cloud_firestore.dart';

/// Types de fêtes pour lesquelles on loue des décors.
enum PartyType {
  mariage('Mariage', '💍'),
  fiancailles('Fiançailles', '💐'),
  anniversaire('Anniversaire', '🎂'),
  autre('Autre fête', '🎉');

  final String label;
  final String emoji;
  const PartyType(this.label, this.emoji);

  static PartyType fromName(String? name) =>
      PartyType.values.firstWhere((t) => t.name == name, orElse: () => PartyType.autre);
}

/// Décor de fête proposé à la location par un vendeur (collection rentals).
///
/// `totalStock` = nombre d'exemplaires que possède le vendeur,
/// `availableStock` = nombre encore libres (le reste est réservé).
class RentalItem {
  final String id;
  final String sellerId;
  final String sellerName;
  final String name;
  final String description;
  final PartyType party;
  final double pricePerDay;
  final int totalStock;
  final int availableStock;
  final String? imageUrl;

  /// Modèle 3D (.glb) facultatif, visible sur la fiche du décor.
  final String? model3dUrl;
  final DateTime createdAt;

  /// Durée maximale d'une location, en jours.
  static const int maxDays = 14;

  const RentalItem({
    required this.id,
    required this.sellerId,
    required this.sellerName,
    required this.name,
    required this.description,
    required this.party,
    required this.pricePerDay,
    required this.totalStock,
    required this.availableStock,
    this.imageUrl,
    this.model3dUrl,
    required this.createdAt,
  });

  bool get isAvailable => availableStock > 0;

  /// Exemplaires actuellement réservés.
  int get reserved => totalStock - availableStock;

  /// Phrase d'état affichée sur les cartes.
  String get stockLabel =>
      isAvailable ? '$availableStock disponible${availableStock > 1 ? 's' : ''}' : 'Tout est réservé';

  /// Message d'erreur si la réservation demandée est impossible, sinon null.
  String? reservationError({required int quantity, required int days}) {
    if (quantity < 1) return 'Choisis au moins 1 exemplaire.';
    if (days < 1 || days > maxDays) return 'La location dure entre 1 et $maxDays jours.';
    if (!isAvailable) return 'Ce décor est entièrement réservé.';
    if (quantity > availableStock) {
      return 'Il ne reste que $availableStock exemplaire${availableStock > 1 ? 's' : ''} disponible${availableStock > 1 ? 's' : ''}.';
    }
    return null;
  }

  /// Message d'erreur si le vendeur ne peut pas fixer ce stock total, sinon null.
  String? stockError(int newTotal) {
    if (newTotal < 0) return 'Le stock ne peut pas être négatif.';
    if (newTotal < reserved) {
      return 'Impossible : $reserved exemplaire${reserved > 1 ? 's sont' : ' est'} déjà réservé${reserved > 1 ? 's' : ''}.';
    }
    return null;
  }

  RentalItem copyWith({
    String? name,
    String? description,
    PartyType? party,
    double? pricePerDay,
    int? totalStock,
    int? availableStock,
    String? imageUrl,
  }) => RentalItem(
    id: id,
    sellerId: sellerId,
    sellerName: sellerName,
    name: name ?? this.name,
    description: description ?? this.description,
    party: party ?? this.party,
    pricePerDay: pricePerDay ?? this.pricePerDay,
    totalStock: totalStock ?? this.totalStock,
    availableStock: availableStock ?? this.availableStock,
    imageUrl: imageUrl ?? this.imageUrl,
    model3dUrl: model3dUrl,
    createdAt: createdAt,
  );

  Map<String, dynamic> toMap() => {
    'sellerId': sellerId,
    'sellerName': sellerName,
    'name': name,
    'description': description,
    'party': party.name,
    'pricePerDay': pricePerDay,
    'totalStock': totalStock,
    'availableStock': availableStock,
    'imageUrl': imageUrl,
    'model3dUrl': model3dUrl,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  factory RentalItem.fromMap(String id, Map<String, dynamic> m) => RentalItem(
    id: id,
    sellerId: m['sellerId'] as String? ?? '',
    sellerName: m['sellerName'] as String? ?? '',
    name: m['name'] as String? ?? '',
    description: m['description'] as String? ?? '',
    party: PartyType.fromName(m['party'] as String?),
    pricePerDay: (m['pricePerDay'] as num?)?.toDouble() ?? 0,
    totalStock: (m['totalStock'] as num?)?.toInt() ?? 0,
    availableStock: (m['availableStock'] as num?)?.toInt() ?? 0,
    imageUrl: m['imageUrl'] as String?,
    model3dUrl: m['model3dUrl'] as String?,
    createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );

  factory RentalItem.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      RentalItem.fromMap(doc.id, doc.data() ?? {});
}
