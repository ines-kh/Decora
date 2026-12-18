import 'package:cross_file/cross_file.dart';

import 'package:dio/dio.dart';

import '../core/constants/env.dart';
import '../core/errors/app_exception.dart';

/// Envoi d'images vers Cloudinary (upload preset non signé).
class CloudinaryService {
  final Dio _dio;

  CloudinaryService({Dio? dio}) : _dio = dio ?? Dio();

  bool get isConfigured => Env.cloudinaryCloudName.isNotEmpty && Env.cloudinaryUploadPreset.isNotEmpty;

  /// Retourne l'URL sécurisée (https) de l'image envoyée.
  Future<String> uploadImage(XFile file, {String folder = 'decora'}) async {
    if (!isConfigured) {
      throw const AppException('Cloudinary n\'est pas configuré (CLOUDINARY_CLOUD_NAME / UPLOAD_PRESET).');
    }
    try {
      final form = FormData.fromMap({
        'file': MultipartFile.fromBytes(await file.readAsBytes(), filename: file.name),
        'upload_preset': Env.cloudinaryUploadPreset,
        'folder': folder,
      });
      final res = await _dio.post<Map<String, dynamic>>(
        'https://api.cloudinary.com/v1_1/${Env.cloudinaryCloudName}/image/upload',
        data: form,
      );
      final url = res.data?['secure_url'] as String?;
      if (url == null) throw const AppException("L'envoi de l'image a échoué.");
      return url;
    } on DioException catch (e) {
      throw AppException.from(e);
    }
  }
}
