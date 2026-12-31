import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/app_constants.dart';
import '../constants/app_strings.dart';
import '../models/user_profile.dart';
import '../utils/database_validator.dart';
import 'firebase_bootstrap.dart';

class UserService {
  UserService({FirebaseFirestore? firestore}) : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  CollectionReference<Map<String, dynamic>> get _usersCollection {
    if (_firestore != null) {
      return _firestore.collection(AppConstants.usersCollection);
    }
    if (!FirebaseBootstrap.isInitialized) {
      throw StateError(AppStrings.firebaseMissingMessage);
    }
    return FirebaseFirestore.instance.collection(AppConstants.usersCollection);
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    final doc = await _usersCollection.doc(uid).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return UserProfile.fromMap(data, docId: doc.id);
  }

  Stream<UserProfile?> watchUserProfile(String uid) {
    if (_firestore == null && !FirebaseBootstrap.isInitialized) {
      return const Stream<UserProfile?>.empty();
    }
    return _usersCollection.doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;
      return UserProfile.fromMap(data, docId: snapshot.id);
    });
  }

  Future<void> createUserProfile(UserProfile profile) async {
    DatabaseValidator.validateUserProfile(profile);
    await _usersCollection.doc(profile.uid).set(profile.toMap(), SetOptions(merge: true));
  }

  Future<void> updateUserProfile(UserProfile profile) async {
    DatabaseValidator.validateUserProfile(profile);
    final updated = profile.copyWith(updatedAt: DateTime.now());
    await _usersCollection.doc(profile.uid).set(
      {
        'fullName': updated.fullName.trim(),
        'phone': updated.phone.trim(),
        'location': updated.location.trim(),
        'bio': updated.bio.trim(),
        'photoUrl': updated.photoUrl.trim(),
        'allowPhoneContact': updated.allowPhoneContact,
        'allowEmailContact': updated.allowEmailContact,
        'updatedAt': Timestamp.fromDate(updated.updatedAt),
      },
      SetOptions(merge: true),
    );
  }
}
