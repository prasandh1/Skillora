import 'package:flutter_test/flutter_test.dart';
import 'package:skillora/models/community_request.dart';
import 'package:skillora/models/skill.dart';
import 'package:skillora/utils/database_validator.dart';
import 'package:skillora/utils/validators.dart';

void main() {
  group('Form Validators', () {
    test('validates email, phone, and passwords', () {
      expect(Validators.email('bad-email'), isNotNull);
      expect(Validators.email('user@example.com'), isNull);

      expect(Validators.phone('12'), isNotNull);
      expect(Validators.phone('+91 98765 43210'), isNull);
      expect(Validators.phone('', required: false), isNull);

      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('secret1'), isNull);
      expect(Validators.confirmPassword('secret2', 'secret1'), isNotNull);
      expect(Validators.confirmPassword('secret1', 'secret1'), isNull);
    });

    test('validates skill fields and experience range', () {
      expect(Validators.title('ab'), isNotNull);
      expect(Validators.title('Home Repair'), isNull);
      expect(Validators.description('short'), isNotNull);
      expect(Validators.description('Detailed community tutoring available.'), isNull);
      expect(Validators.experienceYears('-1'), isNotNull);
      expect(Validators.experienceYears('71'), isNotNull);
      expect(Validators.experienceYears('5'), isNull);
    });
  });

  group('DatabaseValidator', () {
    test('rejects invalid skill category', () {
      final now = DateTime(2026, 12, 31);
      final invalidSkill = Skill(
        id: 's1',
        name: 'Guitar Lessons',
        category: 'UnknownCategory',
        description: 'Acoustic guitar classes for beginners every Saturday.',
        providerId: 'u1',
        providerName: 'Meera',
        experienceYears: 3,
        availability: 'Weekends',
        location: 'Saibaba Colony',
        createdAt: now,
        updatedAt: now,
      );

      expect(
        () => DatabaseValidator.validateSkill(invalidSkill),
        throwsA(isA<ValidationException>()),
      );
    });

    test('accepts valid community request', () {
      final now = DateTime(2026, 12, 31);
      final validRequest = CommunityRequest(
        id: 'r1',
        title: 'Need math tutor',
        description: 'Looking for someone to help with grade 10 algebra.',
        category: 'Education',
        location: 'Peelamedu',
        authorId: 'u2',
        authorName: 'Suresh',
        createdAt: now,
        updatedAt: now,
      );

      expect(() => DatabaseValidator.validateRequest(validRequest), returnsNormally);
    });
  });
}
