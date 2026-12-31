import 'package:firebase_core/firebase_core.dart';

import '../constants/app_strings.dart';

class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _initialized = false;
  static String? _errorMessage;

  static bool get isInitialized => _initialized;
  static String? get errorMessage => _errorMessage;

  /// Initializes Firebase using the platform configuration supplied by the developer
  /// (for Android: `android/app/google-services.json`, or run `flutterfire configure`
  /// to generate `lib/firebase_options.dart`).
  static Future<bool> initialize({FirebaseOptions? options}) async {
    if (_initialized) return true;

    try {
      if (Firebase.apps.isNotEmpty) {
        _initialized = true;
        _errorMessage = null;
        return true;
      }

      if (options != null) {
        await Firebase.initializeApp(options: options);
      } else {
        await Firebase.initializeApp();
      }
      _initialized = true;
      _errorMessage = null;
      return true;
    } catch (error) {
      _initialized = false;
      _errorMessage = '${AppStrings.firebaseMissingMessage}\nDetails: $error';
      return false;
    }
  }
}
