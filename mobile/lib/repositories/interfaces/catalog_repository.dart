import '../../models/catalog_item.dart';

/// Catalogue de meubles (base MySQL, servi par le backend).
abstract class CatalogRepository {
  Future<List<CatalogCategory>> categories();

  Future<List<CatalogItem>> items({int? categoryId, String? query});
}
