import 'package:dio/dio.dart';

import '../../core/errors/app_exception.dart';
import '../../core/network/api_client.dart';
import '../../models/catalog_item.dart';
import '../interfaces/catalog_repository.dart';

class ApiCatalogRepository implements CatalogRepository {
  final Dio _dio;

  ApiCatalogRepository(ApiClient client) : _dio = client.dio;

  @override
  Future<List<CatalogCategory>> categories() async {
    try {
      final res = await _dio.get<List<dynamic>>('/api/catalog/categories');
      return (res.data ?? []).map((e) => CatalogCategory.fromJson((e as Map).cast<String, dynamic>())).toList();
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<List<CatalogItem>> items({int? categoryId, String? query}) async {
    try {
      final res = await _dio.get<List<dynamic>>(
        '/api/catalog',
        queryParameters: {'category': ?categoryId, if (query != null && query.trim().isNotEmpty) 'q': query.trim()},
      );
      return (res.data ?? []).map((e) => CatalogItem.fromJson((e as Map).cast<String, dynamic>())).toList();
    } catch (e) {
      throw AppException.from(e);
    }
  }
}
