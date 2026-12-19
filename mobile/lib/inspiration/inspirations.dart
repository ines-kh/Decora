import '../models/furniture_item.dart';
import '../models/room.dart';
import '../planner/layout.dart';
import '../planner/openings.dart';
import '../repositories/interfaces/item_repository.dart';
import '../repositories/interfaces/room_repository.dart';

/// Familles d'exemples (filtres et catégories de l'accueil).
enum InspirationCategory {
  chambre('Chambres', '🛏️', RoomType.chambre),
  salon('Salons', '🛋️', RoomType.salon),
  repas('Salles à manger', '🍽️', RoomType.cuisine),
  bureau('Bureaux', '💻', RoomType.bureau);

  final String label;
  final String emoji;
  final RoomType roomType;
  const InspirationCategory(this.label, this.emoji, this.roomType);
}

/// Un meuble d'un exemple : dimensions (cm), prix indicatif et place dans la pièce.
class InspiredItem {
  final String name;
  final String category;
  final double width, depth, height, price;
  final Placement at;
  const InspiredItem(this.name, this.category, this.width, this.depth, this.height, this.price, this.at);
}

/// Un exemple d'aménagement prêt à visiter en 3D et à recopier chez soi.
class Inspiration {
  final String id;
  final String title;
  final InspirationCategory category;
  final String style;
  final RoomSpace room;
  final int wallColor;
  final int floorColor;
  final List<RoomOpening> openings;
  final List<InspiredItem> items;
  final List<String> tips;

  const Inspiration({
    required this.id,
    required this.title,
    required this.category,
    required this.style,
    required this.room,
    required this.wallColor,
    required this.floorColor,
    required this.openings,
    required this.items,
    required this.tips,
  });

  double get budget => items.fold(0, (sum, i) => sum + i.price);

  String get sizeLabel {
    String m(double cm) => (cm / 100).toStringAsFixed(1).replaceAll('.', ',');
    return '${m(room.width)} × ${m(room.length)} m';
  }

  List<PlanItem> planItems() => [
    for (final (n, i) in items.indexed)
      PlanItem(
        id: '$id-$n',
        name: i.name,
        category: i.category,
        width: i.width,
        depth: i.depth,
        height: i.height,
        placement: i.at,
      ),
  ];

  /// Crée chez l'utilisateur une pièce identique, meubles déjà placés. Retourne l'identifiant de la pièce.
  Future<String> copyTo(String uid, RoomRepository rooms, ItemRepository itemsRepo) async {
    final now = DateTime.now();
    final roomId = await rooms.addRoom(
      uid,
      Room(
        id: '',
        name: title,
        type: category.roomType,
        widthCm: room.width,
        lengthCm: room.length,
        budget: budget,
        style: style,
        wallColor: wallColor,
        floorColor: floorColor,
        createdAt: now,
        updatedAt: now,
      ),
    );
    for (final i in items) {
      await itemsRepo.addItem(
        uid,
        FurnitureItem(
          id: '',
          roomId: roomId,
          name: i.name,
          category: i.category,
          price: i.price,
          widthCm: i.width,
          depthCm: i.depth,
          heightCm: i.height,
          posX: i.at.x,
          posZ: i.at.z,
          rotationDeg: i.at.rotationDeg,
          createdAt: now,
        ),
      );
    }
    return roomId;
  }
}

// Repère : x de la gauche vers la droite, z du mur nord vers le sud ; rotation 0 = dos au mur nord,
// 90 = dos au mur ouest, 180 = dos au mur sud, 270 = dos au mur est.
const kInspirations = <Inspiration>[
  Inspiration(
    id: 'chambre-cosy',
    title: 'Chambre cosy orange',
    category: InspirationCategory.chambre,
    style: 'Scandinave',
    room: RoomSpace(380, 420),
    wallColor: 0xFFFFD6B0,
    floorColor: 0xFFD9A066,
    openings: [RoomOpening.window(WallSide.east, 210), RoomOpening.door(WallSide.south, 70)],
    items: [
      InspiredItem('Tapis beige', 'Tapis', 220, 160, 2, 180, Placement(190, 190)),
      InspiredItem('Grand lit', 'Lit', 160, 200, 100, 799, Placement(190, 100)),
      InspiredItem('Chevet', 'Table', 45, 40, 55, 120, Placement(80, 20)),
      InspiredItem('Lampe de chevet', 'Lampe', 30, 30, 110, 60, Placement(300, 25)),
      InspiredItem('Armoire', 'Armoire', 160, 55, 200, 499, Placement(27.5, 230, 90)),
      InspiredItem('Plante', 'Décoration', 40, 40, 90, 79, Placement(30, 395)),
    ],
    tips: [
      'La tête du lit contre le mur le plus long donne une impression de calme.',
      'Un tapis qui dépasse autour du lit réchauffe la pièce.',
    ],
  ),
  Inspiration(
    id: 'chambre-studio',
    title: 'Petite chambre d\'étudiant',
    category: InspirationCategory.chambre,
    style: 'Minimaliste',
    room: RoomSpace(300, 350),
    wallColor: 0xFFF6F3EE,
    floorColor: 0xFFEDC493,
    openings: [RoomOpening.window(WallSide.north, 150), RoomOpening.door(WallSide.south, 70)],
    items: [
      InspiredItem('Lit 90', 'Lit', 90, 190, 60, 349, Placement(45, 95)),
      InspiredItem('Bureau', 'Bureau', 100, 50, 75, 199, Placement(250, 25)),
      InspiredItem('Chaise', 'Chaise', 45, 45, 90, 89, Placement(250, 85, 180)),
      InspiredItem('Armoire', 'Armoire', 80, 50, 190, 259, Placement(275, 220, 270)),
      InspiredItem('Lampadaire', 'Lampe', 30, 30, 110, 59, Placement(130, 20)),
    ],
    tips: ['Le bureau près de la fenêtre profite de la lumière du jour.', 'Un lit contre le mur libère le passage.'],
  ),
  Inspiration(
    id: 'salon-chaleureux',
    title: 'Salon chaleureux',
    category: InspirationCategory.salon,
    style: 'Moderne',
    room: RoomSpace(450, 500),
    wallColor: 0xFFF4B183,
    floorColor: 0xFFB57A4A,
    openings: [RoomOpening.window(WallSide.north, 225, width: 180), RoomOpening.door(WallSide.south, 80)],
    items: [
      InspiredItem('Grand tapis', 'Tapis', 250, 180, 2, 220, Placement(240, 260, 90)),
      InspiredItem('Canapé 3 places', 'Canapé', 220, 90, 85, 1199, Placement(405, 260, 270)),
      InspiredItem('Table basse', 'Table', 60, 110, 40, 249, Placement(285, 260)),
      InspiredItem('Meuble TV', 'Étagère', 160, 40, 55, 299, Placement(20, 260, 90)),
      InspiredItem('Fauteuil', 'Chaise', 70, 70, 85, 299, Placement(250, 80)),
      InspiredItem('Plante', 'Décoration', 40, 40, 100, 89, Placement(420, 40)),
      InspiredItem('Lampadaire', 'Lampe', 35, 35, 160, 129, Placement(30, 30)),
    ],
    tips: ['Place le canapé face au meuble TV avec une table basse au milieu.', 'Un tapis réunit le coin salon.'],
  ),
  Inspiration(
    id: 'salon-lecture',
    title: 'Salon coin lecture',
    category: InspirationCategory.salon,
    style: 'Bohème',
    room: RoomSpace(400, 420),
    wallColor: 0xFFDCE7D5,
    floorColor: 0xFFD9A066,
    openings: [RoomOpening.window(WallSide.west, 210), RoomOpening.door(WallSide.south, 80)],
    items: [
      InspiredItem('Tapis', 'Tapis', 200, 140, 2, 150, Placement(200, 180)),
      InspiredItem('Canapé', 'Canapé', 200, 90, 85, 899, Placement(200, 45)),
      InspiredItem('Bibliothèque', 'Étagère', 120, 35, 190, 349, Placement(382.5, 130, 270)),
      InspiredItem('Fauteuil de lecture', 'Chaise', 75, 75, 90, 279, Placement(80, 330, 90)),
      InspiredItem('Lampe de lecture', 'Lampe', 35, 35, 160, 99, Placement(30, 395)),
      InspiredItem('Table d\'appoint', 'Table', 50, 50, 50, 79, Placement(160, 330)),
      InspiredItem('Plante', 'Décoration', 40, 40, 90, 69, Placement(30, 30)),
    ],
    tips: ['Un fauteuil près d\'une fenêtre et une lampe forment un coin lecture.'],
  ),
  Inspiration(
    id: 'repas-famille',
    title: 'Repas en famille',
    category: InspirationCategory.repas,
    style: 'Classique',
    room: RoomSpace(380, 420),
    wallColor: 0xFFFFEBD6,
    floorColor: 0xFF8A5A3C,
    openings: [RoomOpening.window(WallSide.north, 190), RoomOpening.door(WallSide.south, 70)],
    items: [
      InspiredItem('Tapis', 'Tapis', 250, 200, 2, 190, Placement(190, 210)),
      InspiredItem('Table à manger', 'Table', 160, 90, 75, 599, Placement(190, 210)),
      InspiredItem('Chaise', 'Chaise', 45, 45, 90, 89, Placement(145, 140)),
      InspiredItem('Chaise', 'Chaise', 45, 45, 90, 89, Placement(235, 140)),
      InspiredItem('Chaise', 'Chaise', 45, 45, 90, 89, Placement(145, 280, 180)),
      InspiredItem('Chaise', 'Chaise', 45, 45, 90, 89, Placement(235, 280, 180)),
      InspiredItem('Buffet', 'Étagère', 160, 45, 90, 399, Placement(357.5, 210, 270)),
      InspiredItem('Plante', 'Décoration', 40, 40, 90, 69, Placement(30, 30)),
    ],
    tips: ['Laisse au moins 70 cm derrière les chaises pour pouvoir les reculer.'],
  ),
  Inspiration(
    id: 'repas-compact',
    title: 'Coin repas compact',
    category: InspirationCategory.repas,
    style: 'Moderne',
    room: RoomSpace(300, 300),
    wallColor: 0xFFFFD6B0,
    floorColor: 0xFFF1E3CF,
    openings: [RoomOpening.window(WallSide.north, 150), RoomOpening.door(WallSide.south, 90)],
    items: [
      InspiredItem('Table', 'Table', 90, 90, 75, 249, Placement(150, 120)),
      InspiredItem('Chaise', 'Chaise', 45, 45, 90, 79, Placement(150, 50)),
      InspiredItem('Chaise', 'Chaise', 45, 45, 90, 79, Placement(80, 120, 90)),
      InspiredItem('Chaise', 'Chaise', 45, 45, 90, 79, Placement(220, 120, 270)),
      InspiredItem('Rangement', 'Étagère', 100, 35, 90, 159, Placement(17.5, 240, 90)),
    ],
    tips: ['Une petite table carrée tient dans un coin et reste conviviale.'],
  ),
  Inspiration(
    id: 'bureau-maison',
    title: 'Bureau à la maison',
    category: InspirationCategory.bureau,
    style: 'Industriel',
    room: RoomSpace(300, 320),
    wallColor: 0xFFD3E3EE,
    floorColor: 0xFFB57A4A,
    openings: [RoomOpening.window(WallSide.north, 150), RoomOpening.door(WallSide.south, 240)],
    items: [
      InspiredItem('Grand bureau', 'Bureau', 140, 65, 75, 349, Placement(150, 32.5)),
      InspiredItem('Chaise de bureau', 'Chaise', 55, 55, 100, 199, Placement(150, 105, 180)),
      InspiredItem('Étagère', 'Étagère', 100, 30, 190, 179, Placement(15, 180, 90)),
      InspiredItem('Lampe', 'Lampe', 30, 30, 110, 59, Placement(40, 30)),
      InspiredItem('Plante', 'Décoration', 40, 40, 80, 69, Placement(275, 30)),
    ],
    tips: ['Devant la fenêtre ou de côté, l\'écran évite les reflets.'],
  ),
  Inspiration(
    id: 'bureau-partage',
    title: 'Bureau pour deux',
    category: InspirationCategory.bureau,
    style: 'Scandinave',
    room: RoomSpace(360, 340),
    wallColor: 0xFFF6F3EE,
    floorColor: 0xFFEDC493,
    openings: [RoomOpening.window(WallSide.north, 180), RoomOpening.door(WallSide.south, 180)],
    items: [
      InspiredItem('Bureau gauche', 'Bureau', 130, 60, 75, 249, Placement(30, 120, 90)),
      InspiredItem('Chaise', 'Chaise', 50, 50, 95, 149, Placement(95, 120, 270)),
      InspiredItem('Bureau droit', 'Bureau', 130, 60, 75, 249, Placement(330, 120, 270)),
      InspiredItem('Chaise', 'Chaise', 50, 50, 95, 149, Placement(265, 120, 90)),
      InspiredItem('Bibliothèque', 'Étagère', 90, 30, 180, 169, Placement(50, 325, 180)),
      InspiredItem('Plante', 'Décoration', 40, 40, 90, 69, Placement(330, 310)),
    ],
    tips: ['Deux bureaux face aux murs opposés : chacun sa place, un passage au centre.'],
  ),
];
