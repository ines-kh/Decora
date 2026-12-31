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

  const DemoRental(this.name, this.description, this.party, this.pricePerDay, this.stock, this.asset);

  static const _base = 'https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Assets/main/Models';

  String get imageUrl => '$_base/$asset/screenshot/screenshot.jpg';
  String get model3dUrl => '$_base/$asset/glTF-Binary/$asset.glb';
}

/// 18 décors : 4 ou 5 par type de fête, avec photo et modèle 3D.
const kDemoRentals = <DemoRental>[
  // Mariage
  DemoRental(
    'Bouquet en vase de verre',
    'Grand vase en verre avec bouquet de fleurs fraîches pour les tables d\'honneur.',
    PartyType.mariage,
    25,
    20,
    'GlassVaseFlowers',
  ),
  DemoRental(
    'Photophores en verre',
    'Photophores pour bougies : une lumière douce sur chaque table et le long de l\'allée.',
    PartyType.mariage,
    6,
    60,
    'GlassHurricaneCandleHolder',
  ),
  DemoRental(
    'Lanterne de cérémonie',
    'Lanterne en métal vieilli pour border l\'allée et l\'entrée de la salle.',
    PartyType.mariage,
    12,
    30,
    'Lantern',
  ),
  DemoRental(
    'Fauteuil damassé des mariés',
    'Fauteuil classique violet et or, parfait pour la table des mariés.',
    PartyType.mariage,
    45,
    6,
    'ChairDamaskPurplegold',
  ),
  DemoRental(
    'Canapé velours glamour',
    'Canapé 3 places en velours pour le coin photo et le salon des invités.',
    PartyType.mariage,
    120,
    3,
    'GlamVelvetSofa',
  ),
  // Fiançailles
  DemoRental(
    'Plante décorative en pot',
    'Plante d\'intérieur pour habiller l\'entrée et les coins de la salle.',
    PartyType.fiancailles,
    15,
    25,
    'DiffuseTransmissionPlant',
  ),
  DemoRental(
    'Lampe irisée d\'ambiance',
    'Lampe aux reflets irisés pour une ambiance romantique.',
    PartyType.fiancailles,
    18,
    15,
    'IridescenceLamp',
  ),
  DemoRental(
    'Pouf en soie',
    'Pouf moelleux en tissu soyeux pour le coin détente des invités.',
    PartyType.fiancailles,
    14,
    20,
    'SpecularSilkPouf',
  ),
  DemoRental(
    'Plat irisé pour la table',
    'Plat décoratif irisé pour présenter olives, dragées et gourmandises.',
    PartyType.fiancailles,
    8,
    30,
    'IridescentDishWithOlives',
  ),
  // Anniversaire
  DemoRental(
    'Mascotte renard',
    'Figurine de renard pour la table des enfants et les photos.',
    PartyType.anniversaire,
    10,
    12,
    'Fox',
  ),
  DemoRental(
    'Voiture de collection',
    'Voiture rétro en métal pour décorer la table du gâteau.',
    PartyType.anniversaire,
    9,
    10,
    'ToyCar',
  ),
  DemoRental(
    'Appareil photo rétro',
    'Appareil vintage pour le coin photo et le livre d\'or.',
    PartyType.anniversaire,
    11,
    8,
    'AntiqueCamera',
  ),
  DemoRental(
    'Service à thé en porcelaine',
    'Tasse et soucoupe en porcelaine fine pour un goûter d\'anniversaire élégant.',
    PartyType.anniversaire,
    5,
    40,
    'DiffuseTransmissionTeacup',
  ),
  DemoRental(
    'Lampe d\'atelier',
    'Lampe style industriel pour éclairer le buffet.',
    PartyType.anniversaire,
    13,
    10,
    'AnisotropyBarnLamp',
  ),
  // Autre fête
  DemoRental(
    'Panier en osier à cadeaux',
    'Grand panier tressé pour recevoir les cadeaux ou ranger les plaids.',
    PartyType.autre,
    7,
    15,
    'ClearcoatWicker',
  ),
  DemoRental(
    'Chaise rembourrée',
    'Chaise en tissu doux, pieds en bois clair, pour les repas assis.',
    PartyType.autre,
    4,
    50,
    'SheenChair',
  ),
  DemoRental(
    'Canapé bois et cuir',
    'Canapé industriel pour aménager un coin lounge.',
    PartyType.autre,
    95,
    4,
    'SheenWoodLeatherSofa',
  ),
  DemoRental(
    'Lampe lounge articulée',
    'Lampe articulée pour un éclairage précis au bar ou au coin lecture.',
    PartyType.autre,
    10,
    12,
    'LightsPunctualLamp',
  ),
];
