import '../constants/app_constants.dart';
import '../constants/skill_categories.dart';
import '../models/community_request.dart';
import '../models/skill.dart';
import '../models/user_profile.dart';
import 'validators.dart';

class ValidationException implements Exception {
  const ValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract final class DatabaseValidator {
  static void validateUserProfile(UserProfile profile) {
    if (profile.uid.trim().isEmpty) {
      throw const ValidationException('User ID is required.');
    }
    final nameError = Validators.fullName(profile.fullName);
    if (nameError != null) throw ValidationException(nameError);

    final emailError = Validators.email(profile.email);
    if (emailError != null) throw ValidationException(emailError);

    final phoneError = Validators.phone(profile.phone, required: false);
    if (phoneError != null) throw ValidationException(phoneError);

    if (profile.location.trim().isNotEmpty) {
      final locationError = Validators.location(profile.location);
      if (locationError != null) throw ValidationException(locationError);
    }

    if (profile.bio.trim().length > AppConstants.maxNoteLength) {
      throw const ValidationException(
        'Bio must be under ${AppConstants.maxNoteLength} characters.',
      );
    }
  }

  static void validateSkill(Skill skill) {
    if (skill.providerId.trim().isEmpty) {
      throw const ValidationException('Provider ID is required.');
    }
    final nameError = Validators.title(skill.name, label: 'Skill name');
    if (nameError != null) throw ValidationException(nameError);

    final descError = Validators.description(skill.description);
    if (descError != null) throw ValidationException(descError);

    final locError = Validators.location(skill.location);
    if (locError != null) throw ValidationException(locError);

    if (!SkillCategories.names.contains(skill.category)) {
      throw ValidationException('Invalid category: ${skill.category}.');
    }
    if (!AppConstants.availabilityOptions.contains(skill.availability)) {
      throw ValidationException('Invalid availability option: ${skill.availability}.');
    }
    if (skill.experienceYears < 0 || skill.experienceYears > 70) {
      throw const ValidationException('Experience years must be between 0 and 70.');
    }
  }

  static void validateRequest(CommunityRequest request) {
    if (request.authorId.trim().isEmpty) {
      throw const ValidationException('Author ID is required.');
    }
    final titleError = Validators.title(request.title, label: 'Request title');
    if (titleError != null) throw ValidationException(titleError);

    final descError = Validators.description(request.description);
    if (descError != null) throw ValidationException(descError);

    final locError = Validators.location(request.location);
    if (locError != null) throw ValidationException(locError);

    if (!SkillCategories.names.contains(request.category)) {
      throw ValidationException('Invalid category: ${request.category}.');
    }
  }
}
