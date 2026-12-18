import 'package:cross_file/cross_file.dart';

import '../../models/app_user.dart';

abstract class ProfileRepository {
  Stream<AppUser?> watchProfile(String uid);

  Future<void> updateDisplayName(String uid, String name);

  /// Envoie la photo sur Cloudinary puis enregistre l'URL ; retourne l'URL.
  Future<String> updatePhoto(String uid, XFile image);
}
