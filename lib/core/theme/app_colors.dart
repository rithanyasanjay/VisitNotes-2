import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Primary blue palette
  static const Color primaryBlue = Color(0xFF1565C0);
  static const Color accentBlue = Color(0xFF1E88E5);
  static const Color deepNavy = Color(0xFF0D47A1);
  static const Color lightBlueContainer = Color(0xFFE3F2FD);
  static const Color softBlueBorder = Color(0xFFD6E4F5);
  static const Color surfaceTint = Color(0xFFEDF4FC);

  // Neutral white & slate surfaces
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color offWhiteBackground = Color(0xFFF5F8FD);
  static const Color textPrimary = Color(0xFF0F1D2E);
  static const Color textSecondary = Color(0xFF52647A);

  // Semantic status colors
  static const Color success = Color(0xFF1B8A5A);
  static const Color successContainer = Color(0xFFE6F4EE);
  static const Color warning = Color(0xFFD97706);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFC62828);
  static const Color errorContainer = Color(0xFFFDECEC);

  // Dark mode palette (optional toggle in Settings)
  static const Color darkBackground = Color(0xFF0C1524);
  static const Color darkSurface = Color(0xFF132035);
  static const Color darkSurfaceHigh = Color(0xFF1A2B45);
  static const Color darkBorder = Color(0xFF263B59);
  static const Color darkPrimaryBlue = Color(0xFF64B5F6);
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class AppRadii {
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 22;
  static const double pill = 999;
}
