import 'package:flutter/material.dart';
import 'package:krishinetra/core/theme/app_theme.dart';
import 'package:krishinetra/features/auth/presentation/pages/splash_screen.dart';
import 'package:krishinetra/features/landing/landing_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KrishiNetraApp());
}

class KrishiNetraApp extends StatelessWidget {
  const KrishiNetraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KrishiNetra',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      // App entry is the branded Splash screen (fully built but previously
      // never wired up), which then hands off to the Landing page — this
      // restores the complete intended onboarding flow: Splash -> Landing
      // -> Language -> Login -> Dashboard.
      home: const _AppRoot(),
    );
  }
}

class _AppRoot extends StatefulWidget {
  const _AppRoot();

  @override
  State<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<_AppRoot> {
  bool _splashDone = false;

  @override
  Widget build(BuildContext context) {
    if (!_splashDone) {
      return SplashScreen(onFinished: () => setState(() => _splashDone = true));
    }
    return const LandingPage();
  }
}
