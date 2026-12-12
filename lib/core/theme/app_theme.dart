import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// MindMentor's premium, calming design system.
///
/// Inspired by Calm, Headspace, and Wysa — pastel palette,
/// generous whitespace, soft shadows, rounded squircle shapes.
class AppColors {
  AppColors._();

  // ── Primary Palette ──────────────────────────────────────
  static const Color primary = Color(0xFF9ECAFF);
  static const Color primaryLight = Color(0xFFC6DEFF);
  static const Color primaryDark = Color(0xFF7AAEF3);

  // ── Accent / Secondary ──────────────────────────────────
  static const Color secondary = Color(0xFF8BC6A5);
  static const Color secondaryLight = Color(0xFFB5DEC8);
  static const Color accent = Color(0xFFF4C27F);

  // ── Backgrounds (Light) ─────────────────────────────────
  static const Color background = Color(0xFF111417);
  static const Color surface = Color(0xFF1D2023);
  static const Color surfaceVariant = Color(0xFF23272B);
  static const Color warmCream = Color(0xFF111417);

  // ── Backgrounds (Dark) ──────────────────────────────────
  static const Color darkBackground = Color(0xFF111417);
  static const Color darkSurface = Color(0xFF1D2023);
  static const Color darkSurfaceVariant = Color(0xFF23272B);
  static const Color darkElevated = Color(0xFF2A2F34);

  // ── Text (Light) ────────────────────────────────────────
  static const Color textPrimary = Color(0xFFE6E9EE);
  static const Color textSecondary = Color(0xFFB3BAC2);
  static const Color textHint = Color(0xFF7C848D);

  // ── Text (Dark) ─────────────────────────────────────────
  static const Color darkTextPrimary = Color(0xFFE6E9EE);
  static const Color darkTextSecondary = Color(0xFFB3BAC2);
  static const Color darkTextHint = Color(0xFF7C848D);

  // ── Mood Colors ─────────────────────────────────────────
  static const Color moodGreat = Color(0xFF6BCB77);
  static const Color moodGood = Color(0xFF9DC4E8);
  static const Color moodOkay = Color(0xFFF4C27F);
  static const Color moodBad = Color(0xFFE8A87C);
  static const Color moodAwful = Color(0xFFD4726A);

  // ── Emergency ───────────────────────────────────────────
  static const Color emergency = Color(0xFFFFB4AB);
  static const Color emergencyLight = Color(0xFFFDEDED);
  static const Color emergencyDark = Color(0xFF3D1A1A);

  // ── Gradients ───────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFB8D8FF), Color(0xFF9ECAFF), Color(0xFF7FB6FF)],
  );

  static const LinearGradient calmGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1D2023), Color(0xFF111417)],
  );

  static const LinearGradient darkCalmGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1D2023), Color(0xFF111417)],
  );

  static const LinearGradient sunsetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF8E8D4), Color(0xFFE8C4A8), Color(0xFFD4A088)],
  );
}

class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

class AppRadius {
  AppRadius._();

  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double pill = 100;

  static BorderRadius get smBorder => BorderRadius.circular(sm);
  static BorderRadius get mdBorder => BorderRadius.circular(md);
  static BorderRadius get lgBorder => BorderRadius.circular(lg);
  static BorderRadius get xlBorder => BorderRadius.circular(xl);
  static BorderRadius get pillBorder => BorderRadius.circular(pill);
}

class AppShadows {
  AppShadows._();

  static List<BoxShadow> get soft => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get medium => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get elevated => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 32,
          offset: const Offset(0, 12),
        ),
      ];

  static List<BoxShadow> colorShadow(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.3),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];

  /// Softer shadows for dark mode — glow effect instead of drop shadow.
  static List<BoxShadow> get darkSoft => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.2),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];
}

class AppTheme {
  AppTheme._();

  // ═══════════════════════════════════════════════════════════════════════
  // Light Theme
  // ═══════════════════════════════════════════════════════════════════════
  static ThemeData get lightTheme {
    final interTextTheme = GoogleFonts.interTextTheme();
    final jakartaTextTheme = GoogleFonts.plusJakartaSansTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: Color(0xFF0F1215),
        secondary: AppColors.secondary,
        onSecondary: Color(0xFF0F1215),
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.emergency,
      ),
      textTheme: _buildTextTheme(
        interTextTheme,
        jakartaTextTheme,
        Brightness.light,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: jakartaTextTheme.headlineMedium?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
          fontSize: 22,
          letterSpacing: -0.3,
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textHint,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: const Color(0xFF0F1215),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.pillBorder,
          ),
          textStyle: interTextTheme.labelLarge?.copyWith(
            fontSize: 16,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.lgBorder,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgBorder,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgBorder,
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 1.5,
          ),
        ),
        hintStyle: interTextTheme.bodyMedium?.copyWith(
          color: AppColors.textHint,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgBorder,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.surfaceVariant,
        thickness: 1,
        space: AppSpacing.lg,
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════
  // Dark Theme — Midnight blues, soft charcoals, soothing contrast
  // ═══════════════════════════════════════════════════════════════════════
  static ThemeData get darkTheme {
    final interTextTheme = GoogleFonts.interTextTheme(ThemeData.dark().textTheme);
    final jakartaTextTheme = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.dark().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: Color(0xFF0F1215),
        secondary: AppColors.secondary,
        onSecondary: Color(0xFF0F1215),
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkTextPrimary,
        error: AppColors.emergency,
        surfaceContainerHighest: AppColors.darkSurfaceVariant,
      ),
      textTheme: _buildTextTheme(
        interTextTheme,
        jakartaTextTheme,
        Brightness.dark,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: jakartaTextTheme.headlineMedium?.copyWith(
          color: AppColors.darkTextPrimary,
          fontWeight: FontWeight.w700,
          fontSize: 22,
          letterSpacing: -0.3,
        ),
        iconTheme: const IconThemeData(color: AppColors.darkTextPrimary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.darkTextHint,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: const Color(0xFF0F1215),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.pillBorder,
          ),
          textStyle: interTextTheme.labelLarge?.copyWith(
            fontSize: 16,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.lgBorder,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgBorder,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgBorder,
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 1.5,
          ),
        ),
        hintStyle: interTextTheme.bodyMedium?.copyWith(
          color: AppColors.darkTextHint,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgBorder,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.darkSurfaceVariant,
        thickness: 1,
        space: AppSpacing.lg,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.darkElevated,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgBorder,
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════
  // Shared Text Theme Builder
  // ═══════════════════════════════════════════════════════════════════════
  @visibleForTesting
  static TextTheme buildTextThemeForTest(
    TextTheme interBase,
    TextTheme jakartaBase,
    Brightness brightness,
  ) =>
      _buildTextTheme(interBase, jakartaBase, brightness);

  static TextTheme _buildTextTheme(
    TextTheme interBase,
    TextTheme jakartaBase,
    Brightness brightness,
  ) {
    final isLight = brightness == Brightness.light;
    final primary = isLight ? AppColors.textPrimary : AppColors.darkTextPrimary;
    final secondary =
        isLight ? AppColors.textSecondary : AppColors.darkTextSecondary;

    // Every style gets the theme's ink first; the base text themes default to
    // near-black, which vanished on the dark surfaces (emergency row titles).
    return interBase.apply(bodyColor: primary, displayColor: primary).copyWith(
      displayLarge: jakartaBase.displayLarge?.copyWith(
        color: primary,
        fontWeight: FontWeight.w700,
        fontSize: 34,
        letterSpacing: -0.6,
      ),
      headlineLarge: jakartaBase.headlineLarge?.copyWith(
        color: primary,
        fontWeight: FontWeight.w700,
        fontSize: 24,
        letterSpacing: -0.4,
      ),
      headlineMedium: jakartaBase.headlineMedium?.copyWith(
        color: primary,
        fontWeight: FontWeight.w600,
        fontSize: 20,
        letterSpacing: -0.3,
      ),
      headlineSmall: jakartaBase.headlineSmall?.copyWith(
        color: primary,
        fontWeight: FontWeight.w600,
        fontSize: 18,
        letterSpacing: -0.2,
      ),
      titleLarge: jakartaBase.titleLarge?.copyWith(
        color: primary,
        fontWeight: FontWeight.w600,
        fontSize: 18,
        letterSpacing: -0.2,
      ),
      bodyLarge: interBase.bodyLarge?.copyWith(
        color: primary,
        fontWeight: FontWeight.w400,
        fontSize: 16,
        height: 1.6,
      ),
      bodyMedium: interBase.bodyMedium?.copyWith(
        color: secondary,
        fontWeight: FontWeight.w400,
        fontSize: 14,
        height: 1.6,
      ),
      bodySmall: interBase.bodySmall?.copyWith(
        color: secondary,
        fontWeight: FontWeight.w400,
        fontSize: 12,
        height: 1.6,
      ),
      labelLarge: interBase.labelLarge?.copyWith(
        color: primary,
        fontWeight: FontWeight.w400,
        fontSize: 16,
        height: 1.6,
      ),
    );
  }
}
