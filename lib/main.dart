import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'widgets/authentication_gate.dart';
export 'screens/main_navigation_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CampusGuideApp());
}

class CampusGuideApp extends StatelessWidget {
  const CampusGuideApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'CampusGuide',
    // All startup/deep-link entry points must pass the same session gate.
    initialRoute: Navigator.defaultRouteName,
    onGenerateInitialRoutes: (_) => [
      _authenticationRoute(
        const RouteSettings(name: Navigator.defaultRouteName),
      ),
    ],
    onGenerateRoute: _authenticationRoute,
    theme: AppTheme.lightTheme,
  );
}

Route<void> _authenticationRoute(RouteSettings settings) =>
    MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => const AuthenticationGate(),
    );
