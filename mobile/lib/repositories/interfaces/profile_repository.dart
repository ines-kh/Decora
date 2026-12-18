import 'dart:io';

import '../../models/app_user.dart';

abstract class ProfileRepository {
  Stream<AppUser?> watchProfile(String uid);

  Future<void> updateDisplayName(String uid, String name);

  /// Envoie la photo sur Cloudinary puis enregistre l'URL ; retourne l'URL.
  Future<String> updatePhoto(String uid, File image);
}
