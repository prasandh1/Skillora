import 'package:firebase_auth/firebase_auth.dart';

import '../constants/app_strings.dart';
import 'firebase_bootstrap.dart';

class AuthResult {
  const AuthResult({this.user, this.errorMessage});

  final User? user;
  final String? errorMessage;

  bool get isSuccess => errorMessage == null;
}

class AuthService {
  AuthService({FirebaseAuth? firebaseAuth}) : _firebaseAuth = firebaseAuth;

  final FirebaseAuth? _firebaseAuth;

  FirebaseAuth get _auth {
    if (_firebaseAuth != null) return _firebaseAuth;
    if (!FirebaseBootstrap.isInitialized) {
      throw StateError(AppStrings.firebaseMissingMessage);
    }
    return FirebaseAuth.instance;
  }

  User? get currentUser {
    if (_firebaseAuth == null && !FirebaseBootstrap.isInitialized) {
      return null;
    }
    return _auth.currentUser;
  }

  Stream<User?> authStateChanges() {
    if (_firebaseAuth == null && !FirebaseBootstrap.isInitialized) {
      return const Stream<User?>.empty();
    }
    return _auth.authStateChanges();
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return AuthResult(user: credential.user);
    } on FirebaseAuthException catch (e) {
      return AuthResult(errorMessage: mapAuthError(e));
    } on StateError catch (e) {
      return AuthResult(errorMessage: e.message);
    } catch (_) {
      return const AuthResult(errorMessage: AppStrings.genericError);
    }
  }

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user != null) {
        await user.updateDisplayName(fullName.trim());
        await user.reload();
      }
      return AuthResult(user: _auth.currentUser ?? user);
    } on FirebaseAuthException catch (e) {
      return AuthResult(errorMessage: mapAuthError(e));
    } on StateError catch (e) {
      return AuthResult(errorMessage: e.message);
    } catch (_) {
      return const AuthResult(errorMessage: AppStrings.genericError);
    }
  }

  Future<String?> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return mapAuthError(e);
    } on StateError catch (e) {
      return e.message;
    } catch (_) {
      return AppStrings.genericError;
    }
  }

  Future<void> signOut() async {
    if (_firebaseAuth == null && !FirebaseBootstrap.isInitialized) return;
    await _auth.signOut();
  }

  static String mapAuthError(FirebaseAuthException error) {
    return switch (error.code) {
      'invalid-email' => 'The email address format is invalid.',
      'user-disabled' => 'This account has been disabled. Contact community support.',
      'user-not-found' => 'No account found with this email address.',
      'wrong-password' => 'Incorrect password. Please try again.',
      'invalid-credential' => 'Incorrect email or password. Please try again.',
      'email-already-in-use' => 'An account already exists for this email address.',
      'weak-password' => 'Choose a stronger password with at least 6 characters.',
      'too-many-requests' => 'Too many attempts. Please wait a moment and try again.',
      'network-request-failed' => AppStrings.networkError,
      'operation-not-allowed' => 'Email/password sign-in is not enabled in Firebase Console.',
      _ => error.message ?? AppStrings.genericError,
    };
  }
}
