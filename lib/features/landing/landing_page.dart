import 'package:flutter/material.dart';
import 'package:krishinetra/core/theme/app_theme.dart';
import 'package:krishinetra/features/auth/presentation/pages/language_selection_screen.dart';
import 'package:krishinetra/features/auth/domain/models/language_model.dart';
import 'package:krishinetra/features/auth/presentation/pages/login_screen.dart';
import 'package:krishinetra/core/services/auth_service.dart';
import 'package:krishinetra/features/dashboard/dashboard_shell.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    const SizedBox(height: AppSpacing.md),
                    // Gradient hero band — echoes the splash screen's
                    // brand gradient so the app's very first two frames
                    // feel like one continuous, considered moment.
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xxl,
                        horizontal: AppSpacing.lg,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: AppRadii.cardRadius,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.primaryDark, AppColors.primary],
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.14),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withOpacity(0.35),
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.eco_rounded,
                              size: 56,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'KrishiNetra',
                            style: textTheme.displaySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'AI-powered soil and crop intelligence for '
                            'smarter farming.',
                            style: textTheme.titleMedium?.copyWith(
                              color: Colors.white.withOpacity(0.9),
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      alignment: WrapAlignment.center,
                      children: const [
                        _Feature(
                          icon: Icons.science_rounded,
                          text: 'Soil Analysis',
                        ),
                        _Feature(
                          icon: Icons.auto_awesome_rounded,
                          text: 'AI Recommendations',
                        ),
                        _Feature(
                          icon: Icons.eco_rounded,
                          text: 'Organic Alternatives',
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    SizedBox(
                      width: 320,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => LanguageSelectionScreen(
                                // `ctx` here is the LanguageSelectionScreen's own
                                // context — valid only while that screen is still
                                // on the stack. It must NOT be reused after this
                                // screen is replaced below, or Flutter throws
                                // "Looking up a deactivated widget's ancestor is
                                // unsafe" the moment login completes (this was the
                                // bug that made the app appear to freeze on the
                                // login screen).
                                onContinue: (ctx, LanguageOption language) {
                                  Navigator.of(ctx).pushReplacement(
                                    MaterialPageRoute(
                                      // `loginCtx` is LoginScreen's OWN context,
                                      // supplied fresh by this route's builder.
                                      // It stays valid for as long as LoginScreen
                                      // is on the stack, so it's the correct
                                      // context to navigate forward from once
                                      // authentication succeeds — unlike the
                                      // stale `ctx` captured above.
                                      builder: (loginCtx) => LoginScreen(
                                        onAuthenticated: (user) {
                                          Navigator.of(
                                            loginCtx,
                                          ).pushReplacement(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  _DashboardStarter(
                                                    language: language,
                                                    user: user,
                                                  ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                        child: const Text('Get Started'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Chip(
    avatar: Icon(icon, size: 18, color: AppColors.primary),
    label: Text(text),
  );
}

class _DashboardStarter extends StatelessWidget {
  const _DashboardStarter({required this.language, required this.user});
  final LanguageOption language;
  final AuthUser user;

  @override
  Widget build(BuildContext context) => DashboardShell(
    selectedLanguage: language,
    authUser: user,
    onSignOut: () async {
      // `context` here is DashboardShell's own subtree context (passed
      // down from this widget's own build), so it's still valid at the
      // moment "Sign out" is tapped — unlike a context captured from an
      // ancestor screen that may already have been replaced.
      await authService.signOut();
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LandingPage()),
        (route) => false,
      );
    },
  );
}
