import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'constants/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/request_provider.dart';
import 'providers/skill_provider.dart';
import 'services/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => SkillProvider()),
        ChangeNotifierProvider(create: (_) => RequestProvider()),
      ],
      child: Builder(
        builder: (context) {
          return SkilloraApp(
            authProvider: context.read<AuthProvider>(),
            skillProvider: context.read<SkillProvider>(),
            requestProvider: context.read<RequestProvider>(),
            lightTheme: AppTheme.light,
            darkTheme: AppTheme.dark,
          );
        },
      ),
    ),
  );
}
