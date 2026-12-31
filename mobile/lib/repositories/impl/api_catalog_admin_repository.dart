import 'package:dio/dio.dart';

import '../../core/errors/app_exception.dart';
import '../../core/network/api_client.dart';
import '../../models/app_user.dart';
import '../../models/catalog_item.dart';
import '../interfaces/catalog_admin_repository.dart';

class ApiCatalogAdminRepository implements CatalogAdminRepository {
  final Dio _dio;

  ApiCatalogAdminRepository(ApiClient client) : _dio = client.dio;

  Future<T> _call<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> syncRole(UserRole role) => _call(() => _dio.post<void>('/api/users/sync', data: {'role': role.name}));

  @override
  Future<CatalogItem> create(CatalogDraft draft) => _call(() async {
    final res = await _dio.post<Map<String, dynamic>>('/api/catalog', data: draft.toJson());
    return CatalogItem.fromJson(res.data!);
  });

  @override
  Future<CatalogItem> update(int id, CatalogDraft draft) => _call(() async {
    final res = await _dio.put<Map<String, dynamic>>('/api/catalog/$id', data: draft.toJson());
    return CatalogItem.fromJson(res.data!);
  });

  @override
  Future<void> updateStock(int id, int stock) =>
      _call(() => _dio.patch<void>('/api/catalog/$id/stock', data: {'stock': stock}));

  @override
  Future<void> delete(int id) => _call(() => _dio.delete<void>('/api/catalog/$id'));
}
