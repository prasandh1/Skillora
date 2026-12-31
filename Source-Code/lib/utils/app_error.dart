import 'package:firebase_core/firebase_core.dart';

import '../constants/app_strings.dart';
import 'database_validator.dart';

abstract final class AppError {
  static String toUserMessage(Object error) {
    if (error is ValidationException) {
      return error.message;
    }
    if (error is StateError) {
      return error.message;
    }
    if (error is FirebaseException) {
      return switch (error.code) {
        'permission-denied' => AppStrings.permissionError,
        'unavailable' || 'network-request-failed' => AppStrings.networkError,
        'not-found' => 'The requested record could not be found.',
        'deadline-exceeded' => 'The request timed out. Please try again.',
        'unauthenticated' => 'Please sign in again to continue.',
        _ => error.message ?? AppStrings.genericError,
      };
    }
    final text = error.toString().trim();
    if (text.startsWith('Exception: ')) {
      return text.substring('Exception: '.length);
    }
    return text.isEmpty ? AppStrings.genericError : text;
  }
}
