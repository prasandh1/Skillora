import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/app_constants.dart';
import '../constants/app_strings.dart';
import '../models/community_request.dart';
import '../utils/database_validator.dart';
import 'firebase_bootstrap.dart';

class RequestService {
  RequestService({FirebaseFirestore? firestore}) : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  CollectionReference<Map<String, dynamic>> get _requestsCollection {
    if (_firestore != null) {
      return _firestore.collection(AppConstants.requestsCollection);
    }
    if (!FirebaseBootstrap.isInitialized) {
      throw StateError(AppStrings.firebaseMissingMessage);
    }
    return FirebaseFirestore.instance.collection(AppConstants.requestsCollection);
  }

  Stream<List<CommunityRequest>> watchRequests() {
    if (_firestore == null && !FirebaseBootstrap.isInitialized) {
      return const Stream<List<CommunityRequest>>.empty();
    }
    return _requestsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CommunityRequest.fromMap(doc.data(), docId: doc.id))
            .toList());
  }

  Future<List<CommunityRequest>> fetchRequests() async {
    final snapshot = await _requestsCollection.orderBy('createdAt', descending: true).get();
    return snapshot.docs
        .map((doc) => CommunityRequest.fromMap(doc.data(), docId: doc.id))
        .toList();
  }

  Future<CommunityRequest> createRequest(CommunityRequest request) async {
    DatabaseValidator.validateRequest(request);
    final docRef = _requestsCollection.doc();
    final now = DateTime.now();
    final created = request.copyWith(id: docRef.id, createdAt: now, updatedAt: now);
    await docRef.set(created.toMap());
    return created;
  }

  Future<void> updateRequestStatus(String requestId, RequestStatus status) async {
    if (requestId.isEmpty) {
      throw ArgumentError('Request ID is required.');
    }
    await _requestsCollection.doc(requestId).update({
      'status': status.label,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> updateRequest(CommunityRequest request) async {
    if (request.id.isEmpty) {
      throw ArgumentError('Request ID is required.');
    }
    DatabaseValidator.validateRequest(request);
    final updated = request.copyWith(updatedAt: DateTime.now());
    await _requestsCollection.doc(request.id).update(updated.toMap());
  }

  Future<void> deleteRequest(String requestId) async {
    if (requestId.isEmpty) {
      throw ArgumentError('Request ID is required.');
    }
    await _requestsCollection.doc(requestId).delete();
  }
}
