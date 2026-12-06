import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

import 'theme/app_theme.dart';
import 'widgets/authentication_gate.dart';
import 'services/shared_campus_assets.dart';
import 'services/auth_redirect_configuration.dart';
export 'screens/main_navigation_screen.dart';

Future<void> main() async {
  // Capture before Flutter's hash-route startup can normalize error fragments.
  // The callback controller consumes this once; no URL is printed or persisted.
  AuthRedirectConfiguration.captureInitialUri();
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await SharedCampusAssets.load();
  } catch (_) {
    runApp(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'CampusGuide could not load its campus reference files. Please reopen the app or reinstall a verified build.',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return;
  }
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'DM Sans',
    ], await rootBundle.loadString('assets/fonts/DMSans-OFL.txt'));
    yield LicenseEntryWithLineBreaks([
      'Source Serif 4',
    ], await rootBundle.loadString('assets/fonts/SourceSerif4-OFL.txt'));
  });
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
