import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralized color palette for KrishiNetra — a warm, earthy, khadi-cloth
/// palette (soil browns, agricultural greens, mustard/sun yellow) chosen so
/// the app reads as rooted and traditional rather than a generic pale SaaS
/// UI. This is the palette every screen — especially Scan and Results —
/// should feel unmistakably built from.
abstract final class AppColors {
  // Primary: deep agricultural green
  static const Color primary = Color(0xFF2E5E1F);
  static const Color primaryDark = Color(0xFF1B3D12);
  static const Color primaryLight = Color(0xFF5C8A3C);

  // Secondary: terracotta / soil brown — the grounded accent for CTAs
  static const Color secondary = Color(0xFFB4652A);
  static const Color secondaryLight = Color(0xFFD79A6A);
  static const Color secondaryDark = Color(0xFF7A3F16);

  // Accent: warm mustard / sun yellow
  static const Color accent = Color(0xFFD9A441);
  static const Color accentLight = Color(0xFFE8C273);
  static const Color tertiary = accent;

  // Dedicated earthy names used directly by rustic UI (gauges, graphs).
  static const Color terracotta = secondary;
  static const Color soilBrown = Color(0xFF6F4518);
  static const Color mustard = accent;

  static const Color success = Color(0xFF3F7D32);
  static const Color warning = Color(0xFFD9A441);
  static const Color error = Color(0xFFB3452C);
  static const Color info = Color(0xFF3E6B8A);

  // Warm khadi-cloth off-white background with soil-toned card fills.
  static const Color background = Color(0xFFF7F0DE);
  static const Color surface = Color(0xFFFBF6E8);
  static const Color surfaceVariant = Color(0xFFEFE1BE);
  static const Color outline = Color(0xFF8C5A34);

  static const Color textPrimary = Color(0xFF2B2013);
  static const Color textSecondary = Color(0xFF6B5A3F);
}

abstract final class AppRadii {
  static const double card = 18;
  static const double dialog = 24;
  static const double button = 14;
  static const double chip = 12;
  static const double sheet = 24;
  static BorderRadius get cardRadius => BorderRadius.circular(card);
  static BorderRadius get buttonRadius => BorderRadius.circular(button);
  static BorderRadius get chipRadius => BorderRadius.circular(chip);
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Builds the app's [ThemeData].
///
/// Typography is driven by Google Fonts' "Manrope" for display/headline
/// styles and "Inter" for body/UI text, giving KrishiNetra a distinctly
/// premium, legible identity in both bright field conditions and
/// low-light indoor use.
final class AppTheme {
  const AppTheme._();

  static TextTheme _buildTextTheme() {
    final TextTheme displayBase = GoogleFonts.manropeTextTheme();
    final TextTheme bodyBase = GoogleFonts.interTextTheme();

    return bodyBase.copyWith(
      displayLarge: displayBase.displayLarge?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      displayMedium: displayBase.displayMedium?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w800,
      ),
      displaySmall: displayBase.displaySmall?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
      headlineLarge: displayBase.headlineLarge?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: displayBase.headlineMedium?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: displayBase.headlineSmall?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w800,
      ),
      titleLarge: bodyBase.titleLarge?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: bodyBase.titleMedium?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: bodyBase.titleSmall?.copyWith(color: AppColors.textPrimary),
      bodyLarge: bodyBase.bodyLarge?.copyWith(
        color: AppColors.textPrimary,
        height: 1.45,
      ),
      bodyMedium: bodyBase.bodyMedium?.copyWith(
        color: AppColors.textSecondary,
        height: 1.4,
      ),
      bodySmall: bodyBase.bodySmall?.copyWith(color: AppColors.textSecondary),
      labelLarge: bodyBase.labelLarge?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: bodyBase.labelMedium?.copyWith(
        color: AppColors.textSecondary,
      ),
      labelSmall: bodyBase.labelSmall?.copyWith(
        color: AppColors.textSecondary,
      ),
    );
  }

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.secondary,
      onSecondary: Colors.white,
      tertiary: AppColors.tertiary,
      surface: AppColors.surface,
      surfaceContainerHighest: AppColors.surfaceVariant,
      outline: AppColors.outline,
      error: AppColors.error,
    );

    final TextTheme textTheme = _buildTextTheme();

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.adaptivePlatformDensity,

      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardRadius,
          side: const BorderSide(color: AppColors.outline, width: 1.5),
        ),
      ),

      // Large, solid, high-contrast CTAs — terracotta is the primary
      // "do the thing" color (Analyze Soil, Save Report), flat with no
      // drop shadow so it reads as a grounded, stamped block of color.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          backgroundColor: AppColors.terracotta,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.terracotta.withOpacity(0.4),
          disabledForegroundColor: Colors.white70,
          elevation: 0,
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.buttonRadius),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.buttonRadius),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.soilBrown,
          minimumSize: const Size.fromHeight(56),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.buttonRadius),
          side: const BorderSide(color: AppColors.outline, width: 1.5),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.buttonRadius),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        // Warm beige/cream fill (khadi-cloth feel) rather than a pale grey.
        fillColor: AppColors.surfaceVariant.withOpacity(0.55),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.button),
          borderSide: BorderSide(color: AppColors.outline.withOpacity(0.5), width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.button),
          borderSide: BorderSide(color: AppColors.outline.withOpacity(0.5), width: 1.2),
        ),
        // Solid soil-brown border on focus — the grounded "you're in the
        // right field" cue called out for N/P/K/pH entry.
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.button),
          borderSide: const BorderSide(color: AppColors.soilBrown, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.button),
          borderSide: const BorderSide(color: AppColors.error, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.button),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        prefixIconColor: AppColors.soilBrown,
        labelStyle: textTheme.bodyMedium,
        floatingLabelStyle: const TextStyle(color: AppColors.soilBrown, fontWeight: FontWeight.w600),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.textSecondary.withOpacity(0.6),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceVariant,
        selectedColor: AppColors.primary.withOpacity(0.15),
        labelStyle: textTheme.labelMedium,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.chipRadius),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
      ),

      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primary.withOpacity(0.16),
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.labelSmall?.copyWith(
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.textSecondary,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),

      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primary.withOpacity(0.16),
        selectedIconTheme: const IconThemeData(color: AppColors.primary),
        unselectedIconTheme: IconThemeData(
          color: AppColors.textSecondary.withOpacity(0.8),
        ),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.dialog),
        ),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.sheet),
          ),
        ),
      ),

      dividerTheme: DividerThemeData(
        color: AppColors.outline.withOpacity(0.4),
        thickness: 1,
        space: 1,
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.button),
        ),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.surfaceVariant,
      ),

      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: AppRadii.cardRadius),
        iconColor: AppColors.primary,
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.buttonRadius),
      ),
    );
  }
}
