import 'package:cross_file/cross_file.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/errors/app_exception.dart';
import '../../models/app_user.dart';
import '../../services/cloudinary_service.dart';
import '../interfaces/profile_repository.dart';

class FirestoreProfileRepository implements ProfileRepository {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  final CloudinaryService _cloudinary;

  FirestoreProfileRepository({
    required CloudinaryService cloudinary,
    FirebaseFirestore? db,
    FirebaseAuth? auth,
  })  : _cloudinary = cloudinary,
        _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  DocumentReference<Map<String, dynamic>> _doc(String uid) => _db.collection('users').doc(uid);

  @override
  Stream<AppUser?> watchProfile(String uid) {
    return _doc(uid).snapshots().map((d) => d.exists ? AppUser.fromMap({...d.data()!, 'uid': uid}) : null);
  }

  @override
  Future<void> updateDisplayName(String uid, String name) async {
    try {
      await _auth.currentUser?.updateDisplayName(name.trim());
      await _doc(uid).set({'displayName': name.trim()}, SetOptions(merge: true));
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<String> updatePhoto(String uid, XFile image) async {
    try {
      final url = await _cloudinary.uploadImage(image, folder: 'decora/avatars');
      await _auth.currentUser?.updatePhotoURL(url);
      await _doc(uid).set({'photoUrl': url}, SetOptions(merge: true));
      return url;
    } catch (e) {
      throw AppException.from(e);
    }
  }
}
