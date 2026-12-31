import 'package:decora/models/furniture_item.dart';
import 'package:decora/models/purchase_check.dart';
import 'package:decora/models/room.dart';
import 'package:flutter_test/flutter_test.dart';

Room _room({double w = 400, double l = 500, double budget = 2000}) => Room(
  id: 'r',
  name: 'Salon',
  type: RoomType.values.first,
  widthCm: w,
  lengthCm: l,
  budget: budget,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

FurnitureItem _item(double price, {ItemStatus status = ItemStatus.wishlist, double w = 100, double d = 100}) =>
    FurnitureItem(
      id: 'i',
      roomId: 'r',
      name: 'Meuble',
      category: 'Autre',
      price: price,
      widthCm: w,
      depthCm: d,
      heightCm: 80,
      status: status,
      createdAt: DateTime(2026),
    );

void main() {
  group('PurchaseCheck : puis-je acheter ce meuble pour cette pièce ?', () {
    test('un meuble abordable qui rentre est accepté', () {
      final c = PurchaseCheck.evaluate(room: _room(), items: [], price: 800, widthCm: 200, depthCm: 90);
      expect(c.canAdd, isTrue);
      expect(c.remainingBudget, 1200);
    });

    test('le budget restant tient compte des meubles à acheter et achetés, pas de ceux déjà possédés', () {
      final c = PurchaseCheck.evaluate(
        room: _room(budget: 1000),
        items: [
          _item(300),
          _item(200, status: ItemStatus.bought),
          _item(5000, status: ItemStatus.owned),
        ],
        price: 400,
        widthCm: 100,
        depthCm: 100,
      );
      expect(c.remainingBudget, 100);
      expect(c.withinBudget, isTrue);
    });

    test('un achat qui dépasse le budget est refusé', () {
      final c = PurchaseCheck.evaluate(room: _room(budget: 500), items: [], price: 800, widthCm: 100, depthCm: 100);
      expect(c.withinBudget, isFalse);
      expect(c.remainingBudget, -300);
      expect(c.canAdd, isFalse);
    });

    test('un meuble plus grand que la pièce ne rentre pas, même tourné', () {
      final c = PurchaseCheck.evaluate(room: _room(w: 250, l: 300), items: [], price: 100, widthCm: 350, depthCm: 100);
      expect(c.fitsRoom, isFalse);
      expect(c.canAdd, isFalse);
    });

    test('un meuble long passe en le tournant d\'un quart de tour', () {
      final c = PurchaseCheck.evaluate(room: _room(w: 250, l: 400), items: [], price: 100, widthCm: 300, depthCm: 80);
      expect(c.fitsRoom, isTrue);
    });

    test('une pièce déjà très remplie n\'a plus assez de place', () {
      final c = PurchaseCheck.evaluate(
        room: _room(w: 300, l: 300),
        items: [_item(10, w: 250, d: 240)],
        price: 100,
        widthCm: 100,
        depthCm: 100,
      );
      expect(c.fitsRoom, isTrue);
      expect(c.enoughSpace, isFalse);
      expect(c.canAdd, isFalse);
    });
  });
}
