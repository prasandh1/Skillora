import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skillora/constants/app_theme.dart';
import 'package:skillora/screens/auth/login_screen.dart';
import 'package:skillora/screens/home_screen.dart';
import 'package:skillora/screens/main_shell_screen.dart';

void main() {
  testWidgets('LoginScreen validates inputs and toggles password visibility', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: LoginScreen(onLogin: (_, _) async => null),
      ),
    );

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);

    await tester.tap(find.text('Sign In'));
    await tester.pump();
    expect(find.text('Email address is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets('MainShellScreen switches between 4 navigation tabs', (tester) async {
    var selected = 0;

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          return MaterialApp(
            theme: AppTheme.light,
            home: MainShellScreen(
              currentIndex: selected,
              onDestinationSelected: (idx) => setState(() => selected = idx),
              pages: [
                HomeScreen(
                  userName: 'Priya Nair',
                  totalSkills: 12,
                  totalProviders: 8,
                  openRequests: 3,
                  completedRequests: 5,
                  recentSkillsSection: const Text('Recent list'),
                  onExploreSkills: () {},
                  onAddSkill: () {},
                  onOpenRequests: () {},
                ),
                const Center(child: Text('Explore tab')),
                const Center(child: Text('Add tab')),
                const Center(child: Text('Profile tab')),
              ],
            ),
          );
        },
      ),
    );

    expect(find.text('12'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Add Skill'), findsWidgets);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explore tab'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile tab'), findsOneWidget);
  });
}
