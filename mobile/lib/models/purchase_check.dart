import 'furniture_item.dart';
import 'room.dart';

/// Réponse à la question « puis-je acheter ce meuble pour cette pièce ? » :
/// le budget le permet-il, et le meuble tient-il dans l'espace de la pièce ?
class PurchaseCheck {
  /// Part du sol que les meubles ne doivent pas dépasser pour que la pièce reste praticable.
  static const maxFloorUse = 0.7;

  /// Budget restant une fois ce meuble acheté (négatif en cas de dépassement).
  final double remainingBudget;

  /// Le meuble passe dans la pièce (dans un sens ou dans l'autre).
  final bool fitsRoom;

  /// Il reste assez de sol libre pour le poser avec les autres meubles.
  final bool enoughSpace;

  /// Part du sol occupée par les meubles, ce nouveau meuble compris (1 = tout le sol).
  final double floorUse;

  const PurchaseCheck({
    required this.remainingBudget,
    required this.fitsRoom,
    required this.enoughSpace,
    required this.floorUse,
  });

  bool get withinBudget => remainingBudget >= 0;
  bool get canAdd => withinBudget && fitsRoom && enoughSpace;

  /// Les meubles « déjà possédés » ne comptent pas dans le budget, mais ils occupent bien la pièce.
  static PurchaseCheck evaluate({
    required Room room,
    required List<FurnitureItem> items,
    required double price,
    required double widthCm,
    required double depthCm,
  }) {
    final spent = items.where((i) => i.status != ItemStatus.owned).fold<double>(0, (sum, i) => sum + i.price);
    final used = items.fold<double>(0, (sum, i) => sum + i.widthCm * i.depthCm) + widthCm * depthCm;
    final area = room.widthCm * room.lengthCm;
    final fits =
        (widthCm <= room.widthCm && depthCm <= room.lengthCm) || (widthCm <= room.lengthCm && depthCm <= room.widthCm);
    final use = area <= 0 ? 1.0 : used / area;
    return PurchaseCheck(
      remainingBudget: room.budget - spent - price,
      fitsRoom: fits,
      enoughSpace: use <= maxFloorUse,
      floorUse: use,
    );
  }
}
