import 'package:material_ui/material_ui.dart';

import 'constants/app_colors.dart';
import 'constants/app_strings.dart';
import 'models/community_request.dart';
import 'models/skill.dart';
import 'models/user_profile.dart';
import 'providers/auth_provider.dart';
import 'providers/request_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/skill_provider.dart';
import 'routes/app_router.dart';
import 'routes/app_routes.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/main_shell_screen.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/requests/create_request_screen.dart';
import 'screens/requests/requests_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/skills/add_edit_skill_screen.dart';
import 'screens/skills/explore_skills_screen.dart';
import 'screens/skills/skill_detail_screen.dart';
import 'screens/splash_screen.dart';
import 'services/contact_service.dart';
import 'services/firebase_bootstrap.dart';
import 'services/user_service.dart';
import 'utils/app_error.dart';
import 'widgets/empty_state_view.dart';
import 'widgets/skill_card.dart';

class SkilloraApp extends StatefulWidget {
  const SkilloraApp({
    super.key,
    required this.authProvider,
    required this.skillProvider,
    required this.requestProvider,
    this.settingsProvider,
    this.userService,
    this.contactService,
    this.themeMode = ThemeMode.system,
    this.lightTheme,
    this.darkTheme,
    this.onOpenSettings,
  });

  final AuthProvider authProvider;
  final SkillProvider skillProvider;
  final RequestProvider requestProvider;
  final SettingsProvider? settingsProvider;
  final UserService? userService;
  final ContactService? contactService;
  final ThemeMode themeMode;
  final ThemeData? lightTheme;
  final ThemeData? darkTheme;
  final VoidCallback? onOpenSettings;

  @override
  State<SkilloraApp> createState() => _SkilloraAppState();
}

class _SkilloraAppState extends State<SkilloraApp> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final UserService _userService = widget.userService ?? UserService();
  late final ContactService _contactService = widget.contactService ?? ContactService();

  int _selectedTab = 0;
  UserProfile? _profile;
  bool _streamsStarted = false;

  @override
  void initState() {
    super.initState();
    widget.authProvider.addListener(_onAuthChanged);
    widget.skillProvider.addListener(_rebuild);
    widget.requestProvider.addListener(_rebuild);
    widget.settingsProvider?.addListener(_rebuild);
    _onAuthChanged();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _onAuthChanged() {
    final user = widget.authProvider.user;
    if (user != null) {
      if (!_streamsStarted) {
        _streamsStarted = true;
        widget.skillProvider.startListening();
        widget.requestProvider.startListening();
      }
      _loadUserProfile(user.uid, fallbackName: user.displayName ?? '', email: user.email ?? '');
    } else {
      _streamsStarted = false;
      _profile = null;
    }
    if (mounted) setState(() {});
  }

  Future<void> _loadUserProfile(
    String uid, {
    required String fallbackName,
    required String email,
  }) async {
    if (!FirebaseBootstrap.isInitialized) {
      _profile = UserProfile(
        uid: uid,
        fullName: fallbackName,
        email: email,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      if (mounted) setState(() {});
      return;
    }

    try {
      final fetched = await _userService.getUserProfile(uid);
      if (!mounted) return;
      setState(() {
        _profile = fetched ??
            UserProfile(
              uid: uid,
              fullName: fallbackName,
              email: email,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            );
      });
    } catch (_) {
      // Keep fallback profile silently if read fails transiently.
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    _messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : null,
      ),
    );
  }

  UserProfile _currentProfileOrFallback() {
    final user = widget.authProvider.user;
    final now = DateTime.now();
    return _profile ??
        UserProfile(
          uid: user?.uid ?? '',
          fullName: user?.displayName ?? 'Community Member',
          email: user?.email ?? '',
          createdAt: now,
          updatedAt: now,
        );
  }

  void _openSkillDetail(Skill skill) {
    _navigatorKey.currentState?.pushNamed(
      AppRoutes.skillDetail,
      arguments: skill,
    );
  }

  void _openEditSkill(Skill skill) {
    final profile = _currentProfileOrFallback();
    _navigatorKey.currentState?.push(
      MaterialPageRoute<Skill>(
        builder: (_) => AddEditSkillScreen(
          providerId: profile.uid,
          providerName: profile.fullName,
          providerPhone: profile.phone,
          providerEmail: profile.email,
          existingSkill: skill,
          onSave: (updated) => widget.skillProvider.updateSkill(
            updated,
            currentUserId: profile.uid,
          ),
        ),
      ),
    );
  }

  Future<void> _handleDeleteSkill(Skill skill) async {
    final uid = widget.authProvider.user?.uid ?? '';
    final error = await widget.skillProvider.deleteSkill(skill, currentUserId: uid);
    if (error != null) {
      _showSnackBar(error, isError: true);
    } else {
      _navigatorKey.currentState?.pop();
      _showSnackBar('Removed "${skill.name}"');
    }
  }

  Future<void> _handleSignOut() async {
    await widget.authProvider.signOut();
    _selectedTab = 0;
    _navigatorKey.currentState?.pushNamedAndRemoveUntil(
      AppRoutes.login,
      (_) => false,
    );
  }

  @override
  void dispose() {
    widget.authProvider.removeListener(_onAuthChanged);
    widget.skillProvider.removeListener(_rebuild);
    widget.requestProvider.removeListener(_rebuild);
    widget.settingsProvider?.removeListener(_rebuild);
    super.dispose();
  }

  AppRouter _buildRouter() {
    return AppRouter(
      customRoutes: {
        AppRoutes.splash: (_) => SplashScreen(
              isAuthenticated: widget.authProvider.isAuthenticated,
              onResolveRoute: () =>
                  widget.authProvider.isAuthenticated ? AppRoutes.mainShell : AppRoutes.login,
            ),
        AppRoutes.login: (_) => LoginScreen(
              onLogin: (email, password) => widget.authProvider.signIn(
                email: email,
                password: password,
              ),
            ),
        AppRoutes.register: (_) => RegisterScreen(
              onRegister: ({
                required String fullName,
                required String email,
                required String phone,
                required String password,
              }) async {
                final error = await widget.authProvider.register(
                  fullName: fullName,
                  email: email,
                  password: password,
                );
                if (error != null) return error;
                final user = widget.authProvider.user;
                if (user != null) {
                  final now = DateTime.now();
                  final profile = UserProfile(
                    uid: user.uid,
                    fullName: fullName,
                    email: email,
                    phone: phone,
                    createdAt: now,
                    updatedAt: now,
                  );
                  await _userService.createUserProfile(profile);
                  if (mounted) setState(() => _profile = profile);
                }
                return null;
              },
            ),
        AppRoutes.forgotPassword: (_) => ForgotPasswordScreen(
              onResetPassword: widget.authProvider.sendPasswordReset,
            ),
        AppRoutes.mainShell: (_) => _buildMainShell(),
        AppRoutes.skillDetail: (settings) {
          final args = settings.arguments;
          if (args is! Skill) {
            return const Scaffold(
              body: Center(child: Text('Skill details unavailable.')),
            );
          }
          final skill = args;
          final currentUserId = widget.authProvider.user?.uid;
          return SkillDetailScreen(
            skill: skill,
            isOwner: skill.isOwnedBy(currentUserId),
            onEdit: () => _openEditSkill(skill),
            onDelete: () => _handleDeleteSkill(skill),
            onCallProvider: () async {
              final err = await _contactService.callProvider(skill);
              if (err != null) _showSnackBar(err, isError: true);
            },
            onEmailProvider: () async {
              final err = await _contactService.emailProvider(skill);
              if (err != null) _showSnackBar(err, isError: true);
            },
          );
        },
        AppRoutes.requests: (_) => RequestsScreen(
              requests: widget.requestProvider.requests,
              currentUserId: widget.authProvider.user?.uid,
              isLoading: widget.requestProvider.isLoading,
              errorMessage: widget.requestProvider.errorMessage,
              onRefresh: widget.requestProvider.refresh,
              onCreateRequest: () =>
                  _navigatorKey.currentState?.pushNamed(AppRoutes.createRequest),
              onStatusChanged: (CommunityRequest req, RequestStatus status) async {
                final err = await widget.requestProvider.updateStatus(
                  req,
                  status,
                  currentUserId: widget.authProvider.user?.uid ?? '',
                );
                if (err != null) _showSnackBar(err, isError: true);
              },
              onDeleteRequest: (CommunityRequest req) async {
                final err = await widget.requestProvider.deleteRequest(
                  req,
                  currentUserId: widget.authProvider.user?.uid ?? '',
                );
                if (err != null) {
                  _showSnackBar(err, isError: true);
                } else {
                  _showSnackBar('Request deleted');
                }
              },
            ),
        AppRoutes.createRequest: (_) {
          final profile = _currentProfileOrFallback();
          return CreateRequestScreen(
            authorId: profile.uid,
            authorName: profile.fullName,
            initialLocation: profile.location,
            onSubmit: widget.requestProvider.addRequest,
          );
        },
        AppRoutes.editProfile: (_) {
          final profile = _currentProfileOrFallback();
          return EditProfileScreen(
            profile: profile,
            onSave: (updated) async {
              try {
                await _userService.updateUserProfile(updated);
                if (mounted) setState(() => _profile = updated);
                return null;
              } catch (error) {
                return AppError.toUserMessage(error);
              }
            },
          );
        },
        AppRoutes.settings: (_) => SettingsScreen(
              profile: _profile,
              themeMode: widget.settingsProvider?.themeMode ?? widget.themeMode,
              onThemeModeChanged: (mode) => widget.settingsProvider?.setThemeMode(mode),
              onEditProfile: () => _navigatorKey.currentState?.pushNamed(AppRoutes.editProfile),
              onSignOut: _handleSignOut,
            ),
      },
    );
  }

  Widget _buildMainShell() {
    final profile = _currentProfileOrFallback();
    final recentSkills = widget.skillProvider.skills.take(3).toList(growable: false);
    final mySkillsCount = widget.skillProvider.skills
        .where((skill) => skill.isOwnedBy(profile.uid))
        .length;
    final myRequestsCount = widget.requestProvider.requestsByUser(profile.uid).length;

    final recentSection = recentSkills.isEmpty
        ? EmptyStateView(
            icon: Icons.handyman_outlined,
            title: 'No skills listed yet',
            message: 'Share a skill or pull to refresh the community directory.',
            actionLabel: 'Add Skill',
            onAction: () => setState(() => _selectedTab = 2),
          )
        : Column(
            children: recentSkills
                .map(
                  (skill) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SkillCard(
                      skill: skill,
                      isOwner: skill.isOwnedBy(profile.uid),
                      onTap: () => _openSkillDetail(skill),
                    ),
                  ),
                )
                .toList(),
          );

    return MainShellScreen(
      currentIndex: _selectedTab,
      onDestinationSelected: (index) => setState(() => _selectedTab = index),
      pages: [
        HomeScreen(
          userName: profile.fullName,
          totalSkills: widget.skillProvider.totalSkills,
          totalProviders: widget.skillProvider.uniqueProvidersCount,
          openRequests: widget.requestProvider.openRequestsCount,
          completedRequests: widget.requestProvider.completedRequestsCount,
          recentSkillsSection: recentSection,
          onExploreSkills: () => setState(() => _selectedTab = 1),
          onAddSkill: () => setState(() => _selectedTab = 2),
          onOpenRequests: () => _navigatorKey.currentState?.pushNamed(AppRoutes.requests),
          onRefresh: () async {
            await Future.wait([
              widget.skillProvider.refresh(),
              widget.requestProvider.refresh(),
            ]);
          },
        ),
        ExploreSkillsScreen(
          skills: widget.skillProvider.filteredSkills,
          currentUserId: profile.uid,
          isLoading: widget.skillProvider.isLoading,
          errorMessage: widget.skillProvider.errorMessage,
          searchQuery: widget.skillProvider.searchQuery,
          selectedCategory: widget.skillProvider.selectedCategory,
          selectedAvailability: widget.skillProvider.selectedAvailability,
          locationFilter: widget.skillProvider.locationFilter,
          availableLocations: widget.skillProvider.availableLocations,
          onSearchChanged: widget.skillProvider.setSearchQuery,
          onCategoryChanged: widget.skillProvider.setCategory,
          onAvailabilityChanged: widget.skillProvider.setAvailability,
          onLocationChanged: widget.skillProvider.setLocationFilter,
          onClearFilters: widget.skillProvider.clearFilters,
          onSkillTap: _openSkillDetail,
          onAddSkill: () => setState(() => _selectedTab = 2),
          onRefresh: widget.skillProvider.refresh,
        ),
        AddEditSkillScreen(
          providerId: profile.uid,
          providerName: profile.fullName,
          providerPhone: profile.phone,
          providerEmail: profile.email,
          initialAllowPhone: profile.allowPhoneContact,
          initialAllowEmail: profile.allowEmailContact,
          initialLocation: profile.location,
          onSave: widget.skillProvider.addSkill,
        ),
        ProfileScreen(
          profile: profile,
          mySkillsCount: mySkillsCount,
          myRequestsCount: myRequestsCount,
          onEditProfile: () => _navigatorKey.currentState?.pushNamed(AppRoutes.editProfile),
          onOpenSettings: widget.onOpenSettings ??
              () => _navigatorKey.currentState?.pushNamed(AppRoutes.settings),
          onOpenRequests: () => _navigatorKey.currentState?.pushNamed(AppRoutes.requests),
          onSignOut: _handleSignOut,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final router = _buildRouter();

    return MaterialApp(
      title: AppStrings.appName,
      navigatorKey: _navigatorKey,
      scaffoldMessengerKey: _messengerKey,
      debugShowCheckedModeBanner: false,
      theme: widget.lightTheme,
      darkTheme: widget.darkTheme,
      themeMode: widget.settingsProvider?.themeMode ?? widget.themeMode,
      initialRoute: AppRouter.initialRoute,
      onGenerateRoute: router.onGenerateRoute,
    );
  }
}
