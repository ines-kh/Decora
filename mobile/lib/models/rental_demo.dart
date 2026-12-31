import 'rental_item.dart';

/// Décor de démonstration proposé au vendeur pour remplir son stock en un geste.
class DemoRental {
  final String name;
  final String description;
  final PartyType party;
  final double pricePerDay;
  final int stock;

  /// Dossier du modèle dans les glTF Sample Assets de Khronos (modèles 3D libres de droit).
  final String asset;

  /// Format de la capture d'écran du modèle (jpg pour la plupart, gif ou png pour quelques-uns).
  final String shot;

  const DemoRental(
    this.name,
    this.description,
    this.party,
    this.pricePerDay,
    this.stock,
    this.asset, [
    this.shot = 'jpg',
  ]);

  static const _base = 'https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Assets/main/Models';

  String get imageUrl => '$_base/$asset/screenshot/screenshot.$shot';
  String get model3dUrl => '$_base/$asset/glTF-Binary/$asset.glb';
}

/// 18 décors réservés à la location : 4 ou 5 par type de fête, avec photo et modèle 3D.
/// Ce sont d'autres modèles que ceux du catalogue des meubles à vendre.
const kDemoRentals = <DemoRental>[
  // Mariage
  DemoRental(
    'Composition végétale d\'arche',
    'Végétation dense pour habiller l\'arche de cérémonie et l\'entrée.',
    PartyType.mariage,
    30,
    12,
    'ScatterPlant',
  ),
  DemoRental(
    'Anémones de table',
    'Anémones en fleurs pour les centres de table et l\'allée.',
    PartyType.mariage,
    18,
    25,
    'ScatterAnemone',
  ),
  DemoRental(
    'Voiture des mariés',
    'Voiture de concept élégante pour l\'arrivée des mariés et les photos.',
    PartyType.mariage,
    250,
    2,
    'CarConcept',
  ),
  DemoRental(
    'Coupe nacrée de la table d\'honneur',
    'Coupe aux reflets nacrés pour la table d\'honneur.',
    PartyType.mariage,
    20,
    10,
    'IridescenceAbalone',
  ),
  DemoRental(
    'Corset de mariée en vitrine',
    'Corset d\'exposition pour le coin « robes » ou la vitrine de la réception.',
    PartyType.mariage,
    35,
    4,
    'Corset',
  ),
  // Fiançailles
  DemoRental(
    'Avocats pour le buffet',
    'Décor de buffet frais et coloré pour la table des fruits.',
    PartyType.fiancailles,
    6,
    30,
    'Avocado',
  ),
  DemoRental(
    'Bouteille d\'eau design',
    'Bouteille élégante pour chaque table des fiançailles.',
    PartyType.fiancailles,
    4,
    40,
    'WaterBottle',
  ),
  DemoRental(
    'Montre chronographe en vitrine',
    'Montre de luxe à exposer avec les cadeaux des fiancés.',
    PartyType.fiancailles,
    22,
    5,
    'ChronographWatch',
  ),
  DemoRental(
    'Chaussure de la fiancée',
    'Chaussure à exposer sur la table des souvenirs.',
    PartyType.fiancailles,
    12,
    6,
    'MaterialsVariantsShoe',
  ),
  // Anniversaire
  DemoRental(
    'Cônes de jeu de piste',
    'Cônes colorés pour les jeux et le parcours des enfants.',
    PartyType.anniversaire,
    3,
    40,
    'TrafficCone',
  ),
  DemoRental(
    'Lunettes de soleil photobooth',
    'Accessoire du coin photo pour les invités.',
    PartyType.anniversaire,
    4,
    25,
    'SunglassesKhronos',
  ),
  DemoRental(
    'Camion de lait',
    'Petit camion décoratif pour la table des enfants.',
    PartyType.anniversaire,
    9,
    8,
    'CesiumMilkTruck',
    'gif',
  ),
  DemoRental(
    'Mannequin animé',
    'Personnage animé pour décorer l\'entrée de la fête.',
    PartyType.anniversaire,
    15,
    6,
    'CesiumMan',
    'gif',
  ),
  DemoRental(
    'Mascotte Suzanne irisée',
    'Mascotte rigolote aux reflets irisés pour la table du gâteau.',
    PartyType.anniversaire,
    8,
    10,
    'IridescenceSuzanne',
  ),
  // Autre fête
  DemoRental(
    'Brasero de soirée',
    'Pot de braises décoratif pour une soirée en extérieur.',
    PartyType.autre,
    25,
    6,
    'PotOfCoals',
  ),
  DemoRental(
    'Crâne d\'Halloween',
    'Crâne translucide pour une soirée Halloween.',
    PartyType.autre,
    14,
    10,
    'ScatteringSkull',
  ),
  DemoRental(
    'Casque rétro-futuriste',
    'Casque pour une soirée à thème science-fiction.',
    PartyType.autre,
    12,
    8,
    'DamagedHelmet',
    'png',
  ),
  DemoRental('Robot de soirée', 'Robot animé pour une soirée à thème.', PartyType.autre, 20, 4, 'BrainStem', 'gif'),
];

/// Noms des décors de démonstration d'une version précédente (ils réutilisaient des modèles du catalogue des meubles).
/// L'ajout des décors de démo les retire du stock du vendeur s'ils ne sont pas réservés.
const kLegacyDemoNames = <String>{
  'Bouquet en vase de verre',
  'Photophores en verre',
  'Lanterne de cérémonie',
  'Fauteuil damassé des mariés',
  'Canapé velours glamour',
  'Plante décorative en pot',
  'Lampe irisée d\'ambiance',
  'Pouf en soie',
  'Plat irisé pour la table',
  'Mascotte renard',
  'Voiture de collection',
  'Appareil photo rétro',
  'Service à thé en porcelaine',
  'Lampe d\'atelier',
  'Panier en osier à cadeaux',
  'Chaise rembourrée',
  'Canapé bois et cuir',
  'Lampe lounge articulée',
};
