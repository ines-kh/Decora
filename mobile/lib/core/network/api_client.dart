import 'package:dio/dio.dart';

import '../constants/env.dart';

/// Client HTTP vers le backend Decora.
/// Ajoute automatiquement le jeton Firebase de l'utilisateur à chaque requête.
class ApiClient {
  final Dio dio;

  ApiClient({required Future<String?> Function() tokenProvider, Dio? dio})
    : dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: Env.apiBaseUrl,
              connectTimeout: const Duration(seconds: 10),
              sendTimeout: const Duration(seconds: 60),
              receiveTimeout: const Duration(seconds: 90),
            ),
          ) {
    this.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await tokenProvider();
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
      ),
    );
  }
}
