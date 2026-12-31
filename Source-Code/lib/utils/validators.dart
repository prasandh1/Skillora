import '../constants/app_constants.dart';

abstract final class Validators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _phoneRegex = RegExp(r'^[+]?[0-9\s\-()]{7,18}$');

  static String? requiredField(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  static String? fullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Full name is required';
    if (trimmed.length < 2) return 'Enter at least 2 characters';
    if (trimmed.length > AppConstants.maxNameLength) {
      return 'Keep name under ${AppConstants.maxNameLength} characters';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Email address is required';
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? phone(String? value, {bool required = true}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Phone number is required' : null;
    }
    if (!_phoneRegex.hasMatch(trimmed)) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  static String? password(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) return 'Password is required';
    if (raw.length < AppConstants.minPasswordLength) {
      return 'Use at least ${AppConstants.minPasswordLength} characters';
    }
    return null;
  }

  static String? confirmPassword(String? value, String originalPassword) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != originalPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? title(String? value, {String label = 'Title'}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return '$label is required';
    if (trimmed.length < 3) return '$label must be at least 3 characters';
    if (trimmed.length > AppConstants.maxTitleLength) {
      return 'Keep $label under ${AppConstants.maxTitleLength} characters';
    }
    return null;
  }

  static String? description(String? value, {String label = 'Description'}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return '$label is required';
    if (trimmed.length < 10) return '$label must be at least 10 characters';
    if (trimmed.length > AppConstants.maxDescriptionLength) {
      return 'Keep $label under ${AppConstants.maxDescriptionLength} characters';
    }
    return null;
  }

  static String? location(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Location is required';
    if (trimmed.length < 2) return 'Enter a valid neighbourhood or area';
    if (trimmed.length > AppConstants.maxLocationLength) {
      return 'Keep location under ${AppConstants.maxLocationLength} characters';
    }
    return null;
  }

  static String? experienceYears(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Experience is required';
    final years = int.tryParse(trimmed);
    if (years == null || years < 0 || years > 70) {
      return 'Enter years between 0 and 70';
    }
    return null;
  }
}
