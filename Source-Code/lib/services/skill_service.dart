import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/app_constants.dart';
import '../constants/app_strings.dart';
import '../models/skill.dart';
import '../utils/database_validator.dart';
import 'firebase_bootstrap.dart';

class SkillService {
  SkillService({FirebaseFirestore? firestore}) : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  CollectionReference<Map<String, dynamic>> get _skillsCollection {
    if (_firestore != null) {
      return _firestore.collection(AppConstants.skillsCollection);
    }
    if (!FirebaseBootstrap.isInitialized) {
      throw StateError(AppStrings.firebaseMissingMessage);
    }
    return FirebaseFirestore.instance.collection(AppConstants.skillsCollection);
  }

  Stream<List<Skill>> watchSkills() {
    if (_firestore == null && !FirebaseBootstrap.isInitialized) {
      return const Stream<List<Skill>>.empty();
    }
    return _skillsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Skill.fromMap(doc.data(), docId: doc.id))
            .toList());
  }

  Future<List<Skill>> fetchSkills() async {
    final snapshot = await _skillsCollection.orderBy('createdAt', descending: true).get();
    return snapshot.docs
        .map((doc) => Skill.fromMap(doc.data(), docId: doc.id))
        .toList();
  }

  Future<Skill> createSkill(Skill skill) async {
    DatabaseValidator.validateSkill(skill);
    final docRef = _skillsCollection.doc();
    final now = DateTime.now();
    final created = skill.copyWith(id: docRef.id, createdAt: now, updatedAt: now);
    await docRef.set(created.toMap());
    return created;
  }

  Future<void> updateSkill(Skill skill) async {
    if (skill.id.isEmpty) {
      throw ArgumentError('Skill ID is required for updates.');
    }
    DatabaseValidator.validateSkill(skill);
    final updated = skill.copyWith(updatedAt: DateTime.now());
    await _skillsCollection.doc(skill.id).update(updated.toMap());
  }

  Future<void> deleteSkill(String skillId) async {
    if (skillId.isEmpty) {
      throw ArgumentError('Skill ID is required for deletion.');
    }
    await _skillsCollection.doc(skillId).delete();
  }
}
