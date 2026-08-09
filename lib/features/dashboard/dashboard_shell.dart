import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:krishinetra/core/services/auth_service.dart';
import 'package:krishinetra/core/services/report_history_store.dart';
import 'package:krishinetra/core/theme/app_theme.dart';
import 'package:krishinetra/core/widgets/branded_logo_header.dart';
import 'package:krishinetra/core/widgets/ui_kit.dart';
import 'package:krishinetra/features/auth/domain/models/language_model.dart';
import 'package:krishinetra/features/chatbot/presentation/pages/chatbot_screen.dart';
import 'package:krishinetra/features/recommendation/domain/models/soil_models.dart';
import 'package:krishinetra/features/recommendation/presentation/pages/recommendation_report_screen.dart';
import 'package:krishinetra/features/recommendation/presentation/pages/soil_scan_screen.dart';
import 'package:krishinetra/features/schemes/presentation/pages/schemes_screen.dart';

class DashboardShell extends StatefulWidget {
  const DashboardShell({
    required this.selectedLanguage,
    required this.authUser,
    required this.onSignOut,
    super.key,
  });
  final LanguageOption selectedLanguage;
  final AuthUser authUser;
  final VoidCallback onSignOut;

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  int index = 0;

  // Held as mutable state (seeded from the onboarding choice) so the
  // in-app language switcher on the Profile tab can change it live —
  // every screen below reads from here, not from the original
  // onboarding value, so a language change actually takes effect on
  // the next scan or chat message without restarting the app.
  late LanguageOption _language = widget.selectedLanguage;

  final labels = const ['Home', 'Scan', 'Chat', 'Schemes', 'History', 'Profile'];
  final icons = const [
    Icons.home_rounded,
    Icons.science_rounded,
    Icons.smart_toy_rounded,
    Icons.volunteer_activism_rounded,
    Icons.history_rounded,
    Icons.person_rounded,
  ];
  final outlinedIcons = const [
    Icons.home_outlined,
    Icons.science_outlined,
    Icons.smart_toy_outlined,
    Icons.volunteer_activism_outlined,
    Icons.history_outlined,
    Icons.person_outline_rounded,
  ];

  void _changeLanguage(LanguageOption language) {
    setState(() => _language = language);
  }

  Widget _page() {
    switch (index) {
      case 1:
        return SoilScanScreen(language: _language);
      case 2:
        return ChatbotScreen(language: _language);
      case 3:
        return const SchemesScreen();
      case 4:
        return _History(language: _language);
      case 5:
        return _Profile(
          user: widget.authUser,
          onSignOut: widget.onSignOut,
          currentLanguage: _language,
          onLanguageChanged: _changeLanguage,
        );
      default:
        return _Home(
          language: _language.englishName,
          userName: widget.authUser.greetingName,
          onScan: () => setState(() => index = 1),
          onViewHistory: () => setState(() => index = 4),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool wide = MediaQuery.sizeOf(context).width >= 900;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          if (wide)
            NavigationRail(
              selectedIndex: index,
              onDestinationSelected: (v) => setState(() => index = v),
              labelType: NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withOpacity(0.12),
                      ),
                      child: const Icon(
                        Icons.eco_rounded,
                        color: AppColors.primary,
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),
              destinations: List.generate(
                labels.length,
                (i) => NavigationRailDestination(
                  icon: Icon(outlinedIcons[i]),
                  selectedIcon: Icon(icons[i]),
                  label: Text(labels[i]),
                ),
              ),
            ),
          if (wide)
            const VerticalDivider(width: 1, thickness: 1),
          Expanded(child: SafeArea(child: _page())),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (v) => setState(() => index = v),
              destinations: List.generate(
                labels.length,
                (i) => NavigationDestination(
                  icon: Icon(outlinedIcons[i]),
                  selectedIcon: Icon(icons[i]),
                  label: labels[i],
                ),
              ),
            ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Home tab
// ═══════════════════════════════════════════════════════════════════════

class _Home extends StatelessWidget {
  const _Home({
    required this.language,
    required this.userName,
    required this.onScan,
    required this.onViewHistory,
  });
  final String language;
  final String userName;
  final VoidCallback onScan;
  final VoidCallback onViewHistory;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int savedReports = reportHistoryStore.reports.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BrandedLogoHeader(),
              const SizedBox(height: AppSpacing.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back, $userName',
                          style: textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.translate_rounded,
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(language, style: textTheme.bodyMedium),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              // Gradient hero CTA card — mirrors the visual language of the
              // soil-report hero card elsewhere in the app.
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primaryDark, AppColors.primary, AppColors.secondary],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.35),
                      blurRadius: 28,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.16),
                            borderRadius: BorderRadius.circular(
                              AppRadii.chip,
                            ),
                          ),
                          child: const Icon(
                            Icons.science_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(
                              AppRadii.chip,
                            ),
                          ),
                          child: const Text(
                            'AI-powered',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'Check your soil health',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Enter N, P, K and pH values or upload a crop/soil '
                      'photo — get an instant AI diagnosis.',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: onScan,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primaryDark,
                        ),
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: const Text('Start Scan'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              // Quick-stat / feature row
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.folder_copy_rounded,
                      value: '$savedReports',
                      label: 'Saved reports',
                      onTap: onViewHistory,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  const Expanded(
                    child: _StatCard(
                      icon: Icons.wifi_off_rounded,
                      value: 'Offline',
                      label: 'Fallback ready',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('What you get', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              LayoutBuilder(
                builder: (context, constraints) {
                  final bool stack = constraints.maxWidth < 560;
                  final List<Widget> cards = const [
                    _Info(
                      icon: Icons.auto_awesome_rounded,
                      title: 'AI analysis',
                      text: 'Gemini-powered insights with an offline '
                          'fallback engine, so you always get a result.',
                    ),
                    _Info(
                      icon: Icons.eco_rounded,
                      title: 'Organic options',
                      text: 'Practical, low-cost organic alternatives are '
                          'included alongside every fertilizer plan.',
                    ),
                  ];
                  if (stack) {
                    return Column(
                      children: [
                        cards[0],
                        const SizedBox(height: AppSpacing.md),
                        cards[1],
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: cards[0]),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: cards[1]),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    this.onTap,
  });
  final IconData icon;
  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GradientTile(
      onTap: onTap,
      colors: [AppColors.surface, AppColors.primary.withOpacity(0.08)],
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppRadii.chip),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(label, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.title, required this.text});
  final IconData icon;
  final String title;
  final String text;
  @override
  Widget build(BuildContext context) => GradientTile(
    padding: const EdgeInsets.all(AppSpacing.lg),
    colors: [AppColors.surface, AppColors.secondary.withOpacity(0.10)],
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.secondary.withOpacity(0.14),
            borderRadius: BorderRadius.circular(AppRadii.chip),
          ),
          child: Icon(icon, color: AppColors.secondary),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(text, style: Theme.of(context).textTheme.bodyMedium),
      ],
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════════
// History tab
// ═══════════════════════════════════════════════════════════════════════

class _History extends StatefulWidget {
  const _History({required this.language});
  final LanguageOption language;
  @override
  State<_History> createState() => _HistoryState();
}

class _HistoryState extends State<_History> {
  @override
  Widget build(BuildContext context) {
    final List<SoilHealthAssessment> reports = reportHistoryStore.reports;
    final TextTheme textTheme = Theme.of(context).textTheme;

    if (reports.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BrandedLogoHeader(subtitle: 'Scan History'),
            const SizedBox(height: AppSpacing.xxl),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.history_rounded,
                        size: 40,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text('No saved soil reports yet', style: textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Reports you save from a scan will appear here.',
                      style: textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: reports.length + 1,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, i) {
            if (i == 0) {
              return const Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
                child: BrandedLogoHeader(subtitle: 'Scan History'),
              );
            }
            final SoilHealthAssessment r = reports[i - 1];
            // Strict color logic: green > 75, orange 40-74, red < 40 OR
            // a disease/pest was flagged on that report.
            final Color statusColor = KNStatusColor.forScore(
              r.healthScore,
              diseaseDetected: r.hasDiseaseFinding,
            );
            final IconData statusIcon = KNStatusColor.iconForScore(
              r.healthScore,
              diseaseDetected: r.hasDiseaseFinding,
            );

            return Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border(left: BorderSide(color: statusColor, width: 5)),
                boxShadow: AppShadows.soft(statusColor),
              ),
              clipBehavior: Clip.antiAlias,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => RecommendationReportScreen(
                        assessment: r,
                        language: widget.language,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 52,
                          height: 52,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: r.healthScore / 100,
                                strokeWidth: 4,
                                strokeCap: StrokeCap.round,
                                backgroundColor: AppColors.surfaceVariant,
                                valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                              ),
                              Text(
                                '${r.healthScore}',
                                style: textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: statusColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.recommendedCrop,
                                style: textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                DateFormat(
                                  'd MMM y · h:mm a',
                                ).format(r.generatedAt),
                                style: textTheme.bodySmall,
                              ),
                              if (r.hasDiseaseFinding) ...[
                                const SizedBox(height: 4),
                                Text(
                                  '${r.diseaseName}',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: statusColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, color: statusColor, size: 20),
                            const SizedBox(height: 4),
                            Text(
                              r.status.label,
                              style: textTheme.labelSmall?.copyWith(
                                color: statusColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Profile tab
// ═══════════════════════════════════════════════════════════════════════

class _Profile extends StatelessWidget {
  const _Profile({
    required this.user,
    required this.onSignOut,
    required this.currentLanguage,
    required this.onLanguageChanged,
  });
  final AuthUser user;
  final VoidCallback onSignOut;
  final LanguageOption currentLanguage;
  final ValueChanged<LanguageOption> onLanguageChanged;

  Future<void> _openLanguagePicker(BuildContext context) async {
    final LanguageOption? selection = await showModalBottomSheet<LanguageOption>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
      ),
      builder: (sheetContext) {
        final TextTheme textTheme = Theme.of(sheetContext).textTheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Change Language', style: textTheme.titleLarge),
                const SizedBox(height: AppSpacing.md),
                ...LanguageOption.supported.map(
                  (language) => ListTile(
                    shape: RoundedRectangleBorder(borderRadius: AppRadii.cardRadius),
                    tileColor: language.code == currentLanguage.code
                        ? AppColors.primary.withOpacity(0.10)
                        : null,
                    leading: Icon(
                      language.code == currentLanguage.code
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: language.code == currentLanguage.code
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    title: Text(language.nativeName),
                    subtitle: Text(language.englishName),
                    onTap: () => Navigator.of(sheetContext).pop(language),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selection != null) {
      onLanguageChanged(selection);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                ),
                child: Center(
                  child: Text(
                    user.greetingName.isNotEmpty
                        ? user.greetingName[0].toUpperCase()
                        : 'F',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(user.greetingName, style: textTheme.headlineSmall),
              if (user.isGuest) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.tertiary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(AppRadii.chip),
                  ),
                  child: const Text(
                    'Offline Guest Mode',
                    style: TextStyle(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      if (user.phoneNumber != null)
                        _ProfileRow(
                          icon: Icons.phone_rounded,
                          label: 'Phone',
                          value: user.phoneNumber!,
                        ),
                      if (user.email != null)
                        _ProfileRow(
                          icon: Icons.email_rounded,
                          label: 'Email',
                          value: user.email!,
                        ),
                      _ProfileRow(
                        icon: Icons.folder_copy_rounded,
                        label: 'Saved reports',
                        value: '${reportHistoryStore.reports.length}',
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: ListTile(
                  shape: RoundedRectangleBorder(borderRadius: AppRadii.cardRadius),
                  leading: const Icon(Icons.translate_rounded, color: AppColors.primary),
                  title: const Text('Language'),
                  subtitle: Text(
                    '${currentLanguage.nativeName} · ${currentLanguage.englishName}',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _openLanguagePicker(context),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onSignOut,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                  ),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Sign out'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.value,
    this.showDivider = true,
  });
  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Text(label, style: textTheme.bodyMedium),
              const Spacer(),
              Text(
                value,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }
}
