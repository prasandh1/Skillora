import 'package:material_ui/material_ui.dart';

import 'app_routes.dart';

typedef ScreenBuilder = Widget Function(RouteSettings settings);

class AppRouter {
  AppRouter({Map<String, ScreenBuilder>? customRoutes})
      : _customRoutes = customRoutes ?? const {};

  final Map<String, ScreenBuilder> _customRoutes;

  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final builder = _customRoutes[settings.name];
    if (builder != null) {
      return _buildPageRoute(builder(settings), settings);
    }

    return _buildPageRoute(
      _MissingRouteScreen(routeName: settings.name ?? 'unknown'),
      settings,
    );
  }

  PageRoute<dynamic> _buildPageRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 240),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.03, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  static String get initialRoute => AppRoutes.splash;
}

class _MissingRouteScreen extends StatelessWidget {
  const _MissingRouteScreen({required this.routeName});

  final String routeName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page not found')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('No route configured for "$routeName".'),
        ),
      ),
    );
  }
}
