import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillora/app.dart';
import 'package:skillora/models/skill.dart';

void main() {
  group('Skill model', () {
    test('calculates progress and completion state accurately', () {
      final skill = Skill(
        id: 'test-1',
        name: 'Dart Basics',
        category: 'Coding',
        description: 'Practice async and collections.',
        completedMinutes: 60,
        targetMinutes: 120,
        sessionsCount: 2,
        createdAt: DateTime(2026, 12, 1),
      );

      expect(skill.progress, 0.5);
      expect(skill.progressPercent, 50);
      expect(skill.isCompleted, isFalse);

      final finished = skill.copyWith(completedMinutes: 150);
      expect(finished.progress, 1.0);
      expect(finished.progressPercent, 100);
      expect(finished.isCompleted, isTrue);
    });

    test('round-trips through JSON serialization', () {
      final createdAt = DateTime(2026, 12, 1, 9, 30);
      final original = Skill(
        id: 'test-2',
        name: 'UI Design',
        category: 'Design',
        description: 'Create accessible card layouts.',
        completedMinutes: 30,
        targetMinutes: 90,
        sessionsCount: 1,
        createdAt: createdAt,
      );

      final restored = Skill.fromJson(original.toJson());
      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.category, original.category);
      expect(restored.completedMinutes, original.completedMinutes);
      expect(restored.targetMinutes, original.targetMinutes);
      expect(restored.sessionsCount, original.sessionsCount);
      expect(restored.createdAt, original.createdAt);
    });
  });

  testWidgets('Skillora app shell renders navigation and tabs', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const SkilloraApp());
    await tester.pumpAndSettle();

    expect(find.text('Skillora'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Skills'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Skills'));
    await tester.pumpAndSettle();
    expect(find.text('Add skill'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Time by category'), findsOneWidget);
    expect(find.text('Recent sessions'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
  });
}
