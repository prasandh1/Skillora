import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/community_request.dart';
import '../services/request_service.dart';
import '../utils/app_error.dart';

class RequestProvider extends ChangeNotifier {
  RequestProvider({RequestService? requestService})
      : _requestService = requestService ?? RequestService();

  final RequestService _requestService;
  StreamSubscription<List<CommunityRequest>>? _subscription;

  List<CommunityRequest> _requests = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CommunityRequest> get requests => List.unmodifiable(_requests);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get pendingCount =>
      _requests.where((r) => r.status == RequestStatus.pending).length;

  int get inProgressCount =>
      _requests.where((r) => r.status == RequestStatus.inProgress).length;

  int get openRequestsCount =>
      _requests.where((r) => r.status != RequestStatus.completed).length;

  int get completedRequestsCount =>
      _requests.where((r) => r.status == RequestStatus.completed).length;

  Map<RequestStatus, int> get statusSummary => {
        RequestStatus.pending: pendingCount,
        RequestStatus.inProgress: inProgressCount,
        RequestStatus.completed: completedRequestsCount,
      };

  List<CommunityRequest> requestsByUser(String? uid) {
    if (uid == null || uid.isEmpty) return const [];
    return _requests.where((r) => r.authorId == uid).toList(growable: false);
  }

  void startListening() {
    _subscription?.cancel();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _subscription = _requestService.watchRequests().listen(
      (items) {
        _requests = items;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = AppError.toUserMessage(error);
        notifyListeners();
      },
    );
  }

  Future<void> refresh() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _requests = await _requestService.fetchRequests();
    } catch (error) {
      _errorMessage = AppError.toUserMessage(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> addRequest(CommunityRequest request) async {
    try {
      final created = await _requestService.createRequest(request);
      if (!_requests.any((r) => r.id == created.id)) {
        _requests = [created, ..._requests];
        notifyListeners();
      }
      return null;
    } catch (error) {
      return AppError.toUserMessage(error);
    }
  }

  Future<String?> updateRequest(CommunityRequest request, {required String currentUserId}) async {
    if (!request.isOwnedBy(currentUserId)) {
      return 'You can only edit requests that you created.';
    }
    try {
      await _requestService.updateRequest(request);
      _requests = _requests.map((item) => item.id == request.id ? request : item).toList();
      notifyListeners();
      return null;
    } catch (error) {
      return AppError.toUserMessage(error);
    }
  }

  Future<String?> updateStatus(
    CommunityRequest request,
    RequestStatus newStatus, {
    required String currentUserId,
  }) async {
    if (!request.isOwnedBy(currentUserId)) {
      return 'You can only update status for your own requests.';
    }
    if (request.status == newStatus) return null;

    try {
      await _requestService.updateRequestStatus(request.id, newStatus);
      final updated = request.copyWith(status: newStatus, updatedAt: DateTime.now());
      _requests = _requests.map((item) => item.id == request.id ? updated : item).toList();
      notifyListeners();
      return null;
    } catch (error) {
      return AppError.toUserMessage(error);
    }
  }

  Future<String?> deleteRequest(CommunityRequest request, {required String currentUserId}) async {
    if (!request.isOwnedBy(currentUserId)) {
      return 'You can only delete requests that you created.';
    }
    try {
      await _requestService.deleteRequest(request.id);
      _requests = _requests.where((item) => item.id != request.id).toList();
      notifyListeners();
      return null;
    } catch (error) {
      return AppError.toUserMessage(error);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
