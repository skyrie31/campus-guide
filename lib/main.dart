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
    theme: AppTheme.lightTheme,
    home: const AuthenticationGate(),
  );
}
