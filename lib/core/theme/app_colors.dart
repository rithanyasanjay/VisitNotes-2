import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Core brand: Navy Blue
  static const Color navyPrimary = Color(0xFF0B1F3A);
  static const Color navyDeep = Color(0xFF071528);
  static const Color navyMedium = Color(0xFF15325B);
  static const Color navySoft = Color(0xFFEAF0F8);

  // Core accent: Teal
  static const Color tealPrimary = Color(0xFF0D9488);
  static const Color tealBright = Color(0xFF14B8A6);
  static const Color tealDark = Color(0xFF0F766E);
  static const Color tealSoft = Color(0xFFE6F7F5);
  static const Color tealContainer = Color(0xFFCCFBF1);

  // Crisp White & Neutral Slate Surfaces
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color offWhiteCanvas = Color(0xFFF5F8FC);
  static const Color surfaceSubtle = Color(0xFFEEF3F9);
  static const Color borderLight = Color(0xFFDCE5F0);
  static const Color textPrimary = Color(0xFF0B1F3A);
  static const Color textSecondary = Color(0xFF526680);
  static const Color textMuted = Color(0xFF7D90A8);

  // Semantic Status Colors
  static const Color success = Color(0xFF0F766E);
  static const Color successContainer = Color(0xFFE3F7F4);
  static const Color warning = Color(0xFFB45309);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color pending = Color(0xFF1D4ED8);
  static const Color pendingContainer = Color(0xFFE8F0FE);
  static const Color error = Color(0xFFBE123C);
  static const Color errorContainer = Color(0xFFFFE4E6);

  // Dark Navy Theme Palette
  static const Color darkBackground = Color(0xFF071324);
  static const Color darkSurface = Color(0xFF0E2038);
  static const Color darkSurfaceHigh = Color(0xFF162D4D);
  static const Color darkBorder = Color(0xFF233F66);
  static const Color darkTextSecondary = Color(0xFFA3B6CE);

  // Shared Gradients
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      navyDeep,
      navyPrimary,
      navyMedium,
      tealDark,
    ],
    stops: [0.0, 0.42, 0.78, 1.0],
  );

  static const LinearGradient tealGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      tealDark,
      tealPrimary,
      tealBright,
    ],
  );
}

abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 40;

  static const EdgeInsets screenPadding = EdgeInsets.fromLTRB(md, md, md, 108);
  static const EdgeInsets cardPadding = EdgeInsets.all(md);
  static const EdgeInsets cardPaddingLg = EdgeInsets.all(20);
}

abstract final class AppRadii {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 28;
  static const double pill = 999;
}

abstract final class AppShadows {
  static List<BoxShadow> softCard({bool isDark = false}) => isDark
      ? const []
      : [
          BoxShadow(
            color: AppColors.navyPrimary.withValues(alpha: 0.045),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ];

  static List<BoxShadow> heroGlow() => [
        BoxShadow(
          color: AppColors.navyPrimary.withValues(alpha: 0.22),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> tealGlow() => [
        BoxShadow(
          color: AppColors.tealPrimary.withValues(alpha: 0.28),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];
}
