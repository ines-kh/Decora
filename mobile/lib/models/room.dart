import 'package:cloud_firestore/cloud_firestore.dart';

/// Types de pièces proposés dans l'application.
enum RoomType {
  chambre('Chambre', '🛏️'),
  salon('Salon', '🛋️'),
  bureau('Bureau', '💻'),
  cuisine('Cuisine', '🍳'),
  salleDeBain('Salle de bain', '🛁'),
  autre('Autre', '🏠');

  final String label;
  final String emoji;
  const RoomType(this.label, this.emoji);

  static RoomType fromName(String? name) =>
      RoomType.values.firstWhere((t) => t.name == name, orElse: () => RoomType.autre);
}

/// Une pièce de l'utilisateur (collection users/{uid}/rooms).
class Room {
  final String id;
  final String name;
  final RoomType type;
  final double widthCm;
  final double lengthCm;
  final double budget;
  final String style;
  final String? photoUrl;

  /// Couleurs choisies pour la vue 3D (valeur ARGB), null = couleurs par défaut.
  final int? wallColor;
  final int? floorColor;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Room({
    required this.id,
    required this.name,
    required this.type,
    required this.widthCm,
    required this.lengthCm,
    required this.budget,
    this.style = 'Moderne',
    this.photoUrl,
    this.wallColor,
    this.floorColor,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Surface en m².
  double get areaM2 => (widthCm * lengthCm) / 10000;

  /// Dimensions en mètres, par exemple « 4 × 5,5 m ».
  String get dimensionsLabel {
    String m(double cm) => (cm / 100).toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '').replaceAll('.', ',');
    return '${m(widthCm)} × ${m(lengthCm)} m';
  }

  Room copyWith({
    String? name,
    RoomType? type,
    double? widthCm,
    double? lengthCm,
    double? budget,
    String? style,
    String? photoUrl,
    int? wallColor,
    int? floorColor,
  }) {
    return Room(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      widthCm: widthCm ?? this.widthCm,
      lengthCm: lengthCm ?? this.lengthCm,
      budget: budget ?? this.budget,
      style: style ?? this.style,
      photoUrl: photoUrl ?? this.photoUrl,
      wallColor: wallColor ?? this.wallColor,
      floorColor: floorColor ?? this.floorColor,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'type': type.name,
    'widthCm': widthCm,
    'lengthCm': lengthCm,
    'budget': budget,
    'style': style,
    'photoUrl': photoUrl,
    'wallColor': wallColor,
    'floorColor': floorColor,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory Room.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Room(
      id: doc.id,
      name: d['name'] as String? ?? '',
      type: RoomType.fromName(d['type'] as String?),
      widthCm: (d['widthCm'] as num?)?.toDouble() ?? 0,
      lengthCm: (d['lengthCm'] as num?)?.toDouble() ?? 0,
      budget: (d['budget'] as num?)?.toDouble() ?? 0,
      style: d['style'] as String? ?? 'Moderne',
      photoUrl: d['photoUrl'] as String?,
      wallColor: (d['wallColor'] as num?)?.toInt(),
      floorColor: (d['floorColor'] as num?)?.toInt(),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
