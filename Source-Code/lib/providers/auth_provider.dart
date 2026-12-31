import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? authService}) : _authService = authService ?? AuthService() {
    _authSubscription = _authService.authStateChanges().listen((user) {
      _user = user;
      _isInitialized = true;
      notifyListeners();
    });
    _user = _authService.currentUser;
    _isInitialized = true;
  }

  final AuthService _authService;
  StreamSubscription<User?>? _authSubscription;

  User? _user;
  bool _isInitialized = false;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    final result = await _authService.signIn(email: email, password: password);
    _user = result.user ?? _user;
    _errorMessage = result.errorMessage;
    _setLoading(false);
    return result.errorMessage;
  }

  Future<String?> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    final result = await _authService.register(
      fullName: fullName,
      email: email,
      password: password,
    );
    _user = result.user ?? _user;
    _errorMessage = result.errorMessage;
    _setLoading(false);
    return result.errorMessage;
  }

  Future<String?> sendPasswordReset(String email) async {
    _setLoading(true);
    final error = await _authService.sendPasswordResetEmail(email);
    _errorMessage = error;
    _setLoading(false);
    return error;
  }

  Future<void> signOut() async {
    _setLoading(true);
    await _authService.signOut();
    _user = null;
    _errorMessage = null;
    _setLoading(false);
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
