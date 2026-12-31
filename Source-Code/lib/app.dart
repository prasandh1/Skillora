import 'package:material_ui/material_ui.dart';

import 'constants/app_constants.dart';
import 'constants/app_theme.dart';
import 'models/practice_session.dart';
import 'models/skill.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/skills_screen.dart';
import 'services/skill_storage_service.dart';

class SkilloraApp extends StatefulWidget {
  const SkilloraApp({super.key, this.storageService});

  final SkillStorageService? storageService;

  @override
  State<SkilloraApp> createState() => _SkilloraAppState();
}

class _SkilloraAppState extends State<SkilloraApp> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  late final SkillStorageService _storage = widget.storageService ?? SkillStorageService();

  ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;
  List<Skill> _skills = AppConstants.defaultSkills();
  List<PracticeSession> _sessions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final skills = await _storage.loadSkills();
    final sessions = await _storage.loadSessions();
    final themeMode = await _storage.loadThemeMode();
    if (!mounted) return;
    setState(() {
      _skills = skills;
      _sessions = sessions;
      _themeMode = themeMode;
      _isLoading = false;
    });
  }

  void _showMessage(String message) {
    _messengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _handleLogSession(Skill skill) async {
    const minutes = AppConstants.defaultPracticeMinutes;
    final updatedSkills = _skills.map((item) {
      if (item.id != skill.id) return item;
      return item.copyWith(
        completedMinutes: item.completedMinutes + minutes,
        sessionsCount: item.sessionsCount + 1,
      );
    }).toList();

    final session = PracticeSession(
      id: 'session-${DateTime.now().microsecondsSinceEpoch}',
      skillId: skill.id,
      skillName: skill.name,
      minutes: minutes,
      timestamp: DateTime.now(),
    );
    final updatedSessions = [session, ..._sessions].take(50).toList();

    setState(() {
      _skills = updatedSkills;
      _sessions = updatedSessions;
    });

    await _storage.saveSkills(updatedSkills);
    await _storage.saveSessions(updatedSessions);
    _showMessage('Logged +${minutes}m for ${skill.name}');
  }

  Future<void> _handleAddSkill(Skill skill) async {
    final updatedSkills = [skill, ..._skills];
    setState(() => _skills = updatedSkills);
    await _storage.saveSkills(updatedSkills);
    _showMessage('Added "${skill.name}"');
  }

  Future<void> _handleDeleteSkill(Skill skill) async {
    final updatedSkills = _skills.where((item) => item.id != skill.id).toList();
    setState(() => _skills = updatedSkills);
    await _storage.saveSkills(updatedSkills);
    _showMessage('Removed "${skill.name}"');
  }

  Future<void> _handleThemeModeChanged(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    await _storage.saveThemeMode(mode);
  }

  Future<void> _handleResetData() async {
    await _storage.resetAll();
    final defaults = AppConstants.defaultSkills();
    await _storage.saveSkills(defaults);
    if (!mounted) return;
    setState(() {
      _skills = defaults;
      _sessions = [];
      _themeMode = ThemeMode.system;
    });
    _showMessage('Local data reset to defaults');
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      HomeScreen(
        skills: _skills,
        onLogSession: _handleLogSession,
        onNavigateToSkills: () => setState(() => _selectedIndex = 1),
      ),
      SkillsScreen(
        skills: _skills,
        onAddSkill: _handleAddSkill,
        onDeleteSkill: _handleDeleteSkill,
        onLogSession: _handleLogSession,
      ),
      ProgressScreen(
        skills: _skills,
        sessions: _sessions,
      ),
      ProfileScreen(
        themeMode: _themeMode,
        onThemeModeChanged: _handleThemeModeChanged,
        onResetData: _handleResetData,
      ),
    ];

    return MaterialApp(
      title: AppConstants.appName,
      scaffoldMessengerKey: _messengerKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: _isLoading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : Scaffold(
              body: IndexedStack(index: _selectedIndex, children: destinations),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (index) => setState(() => _selectedIndex = index),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.auto_stories_outlined),
                    selectedIcon: Icon(Icons.auto_stories_rounded),
                    label: 'Skills',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.insights_outlined),
                    selectedIcon: Icon(Icons.insights_rounded),
                    label: 'Progress',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline_rounded),
                    selectedIcon: Icon(Icons.person_rounded),
                    label: 'Profile',
                  ),
                ],
              ),
            ),
    );
  }
}
