import 'package:flutter_test/flutter_test.dart';
import 'package:skillora/models/community_request.dart';
import 'package:skillora/models/skill.dart';
import 'package:skillora/models/user_profile.dart';

void main() {
  group('UserProfile model', () {
    test('computes initials and serializes to and from map', () {
      final now = DateTime(2026, 12, 31, 10, 0);
      final profile = UserProfile(
        uid: 'uid-1',
        fullName: 'Priya Nair',
        email: 'priya@example.com',
        phone: '+91 9876543210',
        location: 'RS Puram',
        bio: 'Teaching Flutter and UI basics.',
        createdAt: now,
        updatedAt: now,
      );

      expect(profile.initials, 'PN');
      final restored = UserProfile.fromMap(profile.toMap(), docId: 'uid-1');
      expect(restored.uid, profile.uid);
      expect(restored.fullName, profile.fullName);
      expect(restored.email, profile.email);
      expect(restored.location, profile.location);
      expect(restored.allowPhoneContact, isTrue);
      expect(restored.allowEmailContact, isTrue);
    });
  });

  group('Skill model', () {
    test('computes experience label, ownership, and serialization', () {
      final now = DateTime(2026, 12, 31, 12, 0);
      final skill = Skill(
        id: 'skill-1',
        name: 'Python Tutoring',
        category: 'Education',
        description: 'Weekend mentoring for school and college students.',
        providerId: 'uid-1',
        providerName: 'Priya Nair',
        providerPhone: '+91 9876543210',
        providerEmail: 'priya@example.com',
        experienceYears: 4,
        availability: 'Weekends',
        location: 'Peelamedu',
        createdAt: now,
        updatedAt: now,
      );

      expect(skill.experienceLabel, '4 years exp.');
      expect(skill.isOwnedBy('uid-1'), isTrue);
      expect(skill.isOwnedBy('uid-2'), isFalse);

      final restored = Skill.fromMap(skill.toMap(), docId: 'skill-1');
      expect(restored.id, skill.id);
      expect(restored.name, skill.name);
      expect(restored.category, skill.category);
      expect(restored.experienceYears, 4);
      expect(restored.availability, 'Weekends');
    });

    test('handles beginner and single-year experience labels', () {
      final now = DateTime(2026, 12, 31);
      final beginner = Skill(
        id: 's0',
        name: 'Origami',
        category: 'Art and Design',
        description: 'Simple paper folding sessions for beginners.',
        providerId: 'u1',
        providerName: 'Arun',
        experienceYears: 0,
        availability: 'Flexible',
        location: 'Gandhipuram',
        createdAt: now,
        updatedAt: now,
      );
      expect(beginner.experienceLabel, 'Beginner');
      expect(beginner.copyWith(experienceYears: 1).experienceLabel, '1 year exp.');
    });
  });

  group('CommunityRequest model', () {
    test('parses request statuses and round-trips through map', () {
      expect(RequestStatus.fromString('Pending'), RequestStatus.pending);
      expect(RequestStatus.fromString('In Progress'), RequestStatus.inProgress);
      expect(RequestStatus.fromString('Completed'), RequestStatus.completed);
      expect(RequestStatus.fromString('unknown'), RequestStatus.pending);

      final now = DateTime(2026, 12, 31, 14, 0);
      final request = CommunityRequest(
        id: 'req-1',
        title: 'Need plumbing check',
        description: 'Looking for someone nearby to inspect a leaking valve.',
        category: 'Home Repair',
        location: 'Race Course',
        authorId: 'uid-9',
        authorName: 'Karthik',
        status: RequestStatus.inProgress,
        createdAt: now,
        updatedAt: now,
      );

      expect(request.isOwnedBy('uid-9'), isTrue);
      final restored = CommunityRequest.fromMap(request.toMap(), docId: 'req-1');
      expect(restored.status, RequestStatus.inProgress);
      expect(restored.title, request.title);
      expect(restored.category, 'Home Repair');
    });
  });
}
