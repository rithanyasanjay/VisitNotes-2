import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static TextTheme _buildTextTheme({
    required Color primary,
    required Color secondary,
    bool boldText = false,
  }) {
    final bodyWeight = boldText ? FontWeight.w600 : FontWeight.w400;
    final subWeight = boldText ? FontWeight.w700 : FontWeight.w500;
    final titleWeight = boldText ? FontWeight.w800 : FontWeight.w700;
    final heightBoost = boldText ? 0.08 : 0.0;

    return TextTheme(
      displaySmall: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        height: 1.18 + heightBoost,
        color: primary,
      ),
      headlineMedium: TextStyle(
        fontSize: 25,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        height: 1.22 + heightBoost,
        color: primary,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
        height: 1.24 + heightBoost,
        color: primary,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: titleWeight,
        letterSpacing: -0.25,
        height: 1.3 + heightBoost,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontSize: 16.5,
        fontWeight: titleWeight,
        letterSpacing: -0.1,
        height: 1.34 + heightBoost,
        color: primary,
      ),
      titleSmall: TextStyle(
        fontSize: 14.5,
        fontWeight: titleWeight,
        letterSpacing: 0.0,
        height: 1.36 + heightBoost,
        color: primary,
      ),
      bodyLarge: TextStyle(
        fontSize: 15.5,
        fontWeight: bodyWeight,
        height: 1.52 + heightBoost,
        color: primary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.5,
        fontWeight: bodyWeight,
        height: 1.5 + heightBoost,
        color: primary,
      ),
      bodySmall: TextStyle(
        fontSize: 13,
        fontWeight: subWeight,
        height: 1.44 + heightBoost,
        color: secondary,
      ),
      labelLarge: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.15,
        color: primary,
      ),
      labelMedium: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
        color: primary,
      ),
      labelSmall: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.35,
        color: secondary,
      ),
    );
  }

  static ThemeData get light => buildLight();
  static ThemeData get dark => buildDark();

  static ThemeData buildLight({
    bool largeButtons = false,
    bool boldText = false,
    bool highContrast = false,
  }) {
    final primaryText =
        highContrast ? const Color(0xFF040D1A) : AppColors.textPrimary;
    final secondaryText =
        highContrast ? const Color(0xFF283A52) : AppColors.textSecondary;
    final borderColor =
        highContrast ? AppColors.navyPrimary : AppColors.borderLight;
    final borderWidth = highContrast ? 1.6 : 1.0;

    final buttonHeight = largeButtons ? 60.0 : 52.0;
    final secondaryButtonHeight = largeButtons ? 58.0 : 50.0;
    final iconSize = largeButtons ? 28.0 : 24.0;
    final navHeight = largeButtons ? 84.0 : 74.0;

    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.navyPrimary,
      onPrimary: AppColors.pureWhite,
      primaryContainer: AppColors.navySoft,
      onPrimaryContainer: AppColors.navyPrimary,
      secondary: highContrast ? AppColors.tealDark : AppColors.tealPrimary,
      onSecondary: AppColors.pureWhite,
      secondaryContainer: AppColors.tealSoft,
      onSecondaryContainer: AppColors.tealDark,
      tertiary: AppColors.tealBright,
      onTertiary: AppColors.navyDeep,
      tertiaryContainer: AppColors.tealContainer,
      onTertiaryContainer: AppColors.tealDark,
      error: AppColors.error,
      onError: AppColors.pureWhite,
      errorContainer: AppColors.errorContainer,
      onErrorContainer: AppColors.error,
      surface: AppColors.pureWhite,
      onSurface: primaryText,
      onSurfaceVariant: secondaryText,
      outline: borderColor,
      outlineVariant: AppColors.surfaceSubtle,
      surfaceContainerLowest: AppColors.pureWhite,
      surfaceContainerLow: AppColors.offWhiteCanvas,
      surfaceContainer: AppColors.surfaceSubtle,
      surfaceContainerHigh: AppColors.navySoft,
      surfaceContainerHighest: AppColors.tealSoft,
    );

    final textTheme = _buildTextTheme(
      primary: primaryText,
      secondary: secondaryText,
      boldText: boldText,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.offWhiteCanvas,
      iconTheme: IconThemeData(color: primaryText, size: iconSize),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: Size(largeButtons ? 52 : 44, largeButtons ? 52 : 44),
          iconSize: largeButtons ? 26 : 22,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.pureWhite,
        foregroundColor: AppColors.navyPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleSpacing: AppSpacing.md,
        titleTextStyle: TextStyle(
          fontSize: largeButtons ? 22 : 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.35,
          color: primaryText,
        ),
        iconTheme: IconThemeData(
          color: AppColors.navyPrimary,
          size: largeButtons ? 26 : 22,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.pureWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: BorderSide(color: borderColor, width: borderWidth),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.navyPrimary,
          foregroundColor: AppColors.pureWhite,
          elevation: 0,
          minimumSize: Size(0, buttonHeight),
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: largeButtons ? 16 : 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: TextStyle(
            fontSize: largeButtons ? 16.5 : 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.15,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor:
              highContrast ? AppColors.tealDark : AppColors.tealPrimary,
          foregroundColor: AppColors.pureWhite,
          elevation: 0,
          minimumSize: Size(0, secondaryButtonHeight),
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: largeButtons ? 16 : 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: TextStyle(
            fontSize: largeButtons ? 16.5 : 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navyPrimary,
          backgroundColor: AppColors.pureWhite,
          side: BorderSide(
            color: borderColor,
            width: highContrast ? 1.8 : 1.4,
          ),
          minimumSize: Size(0, secondaryButtonHeight),
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: largeButtons ? 16 : 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: TextStyle(
            fontSize: largeButtons ? 16 : 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.tealDark,
          minimumSize: Size(0, largeButtons ? 48 : 40),
          textStyle: TextStyle(
            fontSize: largeButtons ? 15.5 : 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor:
            highContrast ? AppColors.tealDark : AppColors.tealPrimary,
        foregroundColor: AppColors.pureWhite,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        extendedPadding: EdgeInsets.symmetric(
          horizontal: largeButtons ? 24 : 18,
          vertical: largeButtons ? 16 : 12,
        ),
        extendedTextStyle: TextStyle(
          fontSize: largeButtons ? 16 : 14.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.15,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.offWhiteCanvas,
        labelStyle: TextStyle(
          color: secondaryText,
          fontSize: boldText ? 14.5 : 14,
          fontWeight: boldText ? FontWeight.w700 : FontWeight.w500,
        ),
        hintStyle: TextStyle(
          color: highContrast ? secondaryText : AppColors.textMuted,
          fontSize: 14,
        ),
        prefixIconColor:
            highContrast ? AppColors.tealDark : AppColors.tealPrimary,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: largeButtons ? 18 : 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: borderColor, width: borderWidth),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: borderColor, width: borderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(
            color: highContrast ? AppColors.navyPrimary : AppColors.tealPrimary,
            width: 2.0,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: const BorderSide(color: AppColors.error, width: 2.0),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.pureWhite,
        selectedColor: AppColors.navyPrimary,
        checkmarkColor: AppColors.pureWhite,
        side: BorderSide(color: borderColor, width: borderWidth),
        padding: EdgeInsets.symmetric(
          horizontal: largeButtons ? 14 : 10,
          vertical: largeButtons ? 9 : 6,
        ),
        labelStyle: TextStyle(
          fontSize: largeButtons ? 14 : 13,
          fontWeight: boldText ? FontWeight.w700 : FontWeight.w600,
          color: primaryText,
        ),
        secondaryLabelStyle: TextStyle(
          fontSize: largeButtons ? 14 : 13,
          fontWeight: FontWeight.w700,
          color: AppColors.pureWhite,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.pureWhite,
        surfaceTintColor: Colors.transparent,
        indicatorColor: highContrast
            ? AppColors.tealContainer
            : AppColors.tealSoft,
        elevation: 0,
        height: navHeight,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: largeButtons ? 13 : 12,
            fontWeight:
                (isSelected || boldText) ? FontWeight.w800 : FontWeight.w600,
            letterSpacing: 0.1,
            color: isSelected
                ? AppColors.navyPrimary
                : (highContrast ? secondaryText : AppColors.textMuted),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected
                ? AppColors.tealDark
                : (highContrast ? secondaryText : AppColors.textMuted),
            size: largeButtons ? 28 : 24,
          );
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.pureWhite;
          return highContrast ? secondaryText : AppColors.textMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return highContrast ? AppColors.tealDark : AppColors.tealPrimary;
          }
          return AppColors.surfaceSubtle;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return highContrast ? AppColors.tealDark : AppColors.tealPrimary;
          }
          return borderColor;
        }),
      ),
      dividerTheme: DividerThemeData(
        color: highContrast ? AppColors.navySoft : AppColors.borderLight,
        thickness: highContrast ? 1.4 : 1,
        space: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.pureWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.navyPrimary,
        contentTextStyle: const TextStyle(
          color: AppColors.pureWhite,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
    );
  }

  static ThemeData buildDark({
    bool largeButtons = false,
    bool boldText = false,
    bool highContrast = false,
  }) {
    final secondaryText =
        highContrast ? const Color(0xFFD5E4F5) : AppColors.darkTextSecondary;
    final borderColor =
        highContrast ? AppColors.tealBright : AppColors.darkBorder;
    final borderWidth = highContrast ? 1.6 : 1.0;

    final buttonHeight = largeButtons ? 60.0 : 52.0;
    final secondaryButtonHeight = largeButtons ? 58.0 : 50.0;
    final iconSize = largeButtons ? 28.0 : 24.0;
    final navHeight = largeButtons ? 84.0 : 74.0;

    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.tealBright,
      onPrimary: AppColors.navyDeep,
      primaryContainer: AppColors.darkSurfaceHigh,
      onPrimaryContainer: AppColors.pureWhite,
      secondary: AppColors.tealBright,
      onSecondary: AppColors.navyDeep,
      secondaryContainer: const Color(0xFF133840),
      onSecondaryContainer: AppColors.tealContainer,
      tertiary: const Color(0xFF5EEAD4),
      onTertiary: AppColors.navyDeep,
      error: const Color(0xFFFB7185),
      onError: AppColors.navyDeep,
      errorContainer: const Color(0xFF4C1423),
      onErrorContainer: const Color(0xFFFFD6DC),
      surface: AppColors.darkSurface,
      onSurface: AppColors.pureWhite,
      onSurfaceVariant: secondaryText,
      outline: borderColor,
      outlineVariant: const Color(0xFF1A3152),
      surfaceContainerLowest: AppColors.darkBackground,
      surfaceContainerLow: AppColors.darkSurface,
      surfaceContainer: AppColors.darkSurfaceHigh,
      surfaceContainerHigh: const Color(0xFF1D385E),
      surfaceContainerHighest: const Color(0xFF244572),
    );

    final textTheme = _buildTextTheme(
      primary: AppColors.pureWhite,
      secondary: secondaryText,
      boldText: boldText,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.darkBackground,
      iconTheme: IconThemeData(color: AppColors.pureWhite, size: iconSize),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: Size(largeButtons ? 52 : 44, largeButtons ? 52 : 44),
          iconSize: largeButtons ? 26 : 22,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        foregroundColor: AppColors.pureWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: largeButtons ? 22 : 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.35,
          color: AppColors.pureWhite,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: BorderSide(color: borderColor, width: borderWidth),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.tealBright,
          foregroundColor: AppColors.navyDeep,
          minimumSize: Size(0, buttonHeight),
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: largeButtons ? 16 : 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: TextStyle(
            fontSize: largeButtons ? 16.5 : 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.tealBright,
          side: BorderSide(color: borderColor, width: highContrast ? 1.8 : 1.4),
          minimumSize: Size(0, secondaryButtonHeight),
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: largeButtons ? 16 : 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: TextStyle(
            fontSize: largeButtons ? 16 : 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.tealBright,
          minimumSize: Size(0, largeButtons ? 48 : 40),
          textStyle: TextStyle(
            fontSize: largeButtons ? 15.5 : 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.tealBright,
        foregroundColor: AppColors.navyDeep,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        extendedPadding: EdgeInsets.symmetric(
          horizontal: largeButtons ? 24 : 18,
          vertical: largeButtons ? 16 : 12,
        ),
        extendedTextStyle: TextStyle(
          fontSize: largeButtons ? 16 : 14.5,
          fontWeight: FontWeight.w800,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurfaceHigh,
        prefixIconColor: AppColors.tealBright,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: largeButtons ? 18 : 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: borderColor, width: borderWidth),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: borderColor, width: borderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: const BorderSide(color: AppColors.tealBright, width: 2.0),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkSurfaceHigh,
        selectedColor: AppColors.tealBright,
        checkmarkColor: AppColors.navyDeep,
        side: BorderSide(color: borderColor, width: borderWidth),
        padding: EdgeInsets.symmetric(
          horizontal: largeButtons ? 14 : 10,
          vertical: largeButtons ? 9 : 6,
        ),
        labelStyle: TextStyle(
          fontSize: largeButtons ? 14 : 13,
          fontWeight: boldText ? FontWeight.w700 : FontWeight.w600,
          color: AppColors.pureWhite,
        ),
        secondaryLabelStyle: TextStyle(
          fontSize: largeButtons ? 14 : 13,
          fontWeight: FontWeight.w700,
          color: AppColors.navyDeep,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.tealBright.withValues(alpha: 0.22),
        height: navHeight,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: largeButtons ? 13 : 12,
            fontWeight:
                (isSelected || boldText) ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? AppColors.tealBright : secondaryText,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? AppColors.tealBright : secondaryText,
            size: largeButtons ? 28 : 24,
          );
        }),
      ),
      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: highContrast ? 1.4 : 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkSurfaceHigh,
        contentTextStyle: const TextStyle(color: AppColors.pureWhite),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
    );
  }
}
