import '../../models/furniture_item.dart';

abstract class ItemRepository {
  Stream<List<FurnitureItem>> watchItems(String uid, String roomId);

  Future<void> addItem(String uid, FurnitureItem item);

  Future<void> updateItem(String uid, FurnitureItem item);

  Future<void> deleteItem(String uid, String roomId, String itemId);
}
