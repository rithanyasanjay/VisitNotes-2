import 'package:material_ui/material_ui.dart';

import '../core/localization/app_localizations.dart';
import '../core/theme/app_colors.dart';

/// Compact navy/white/teal EN | தமிழ் switcher pill for headers & cards.
class LanguageSwitcherPill extends StatelessWidget {
  const LanguageSwitcherPill({
    super.key,
    this.onDark = false,
  });

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final service = context.lang;
    final current = service.language;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final containerColor = onDark
        ? AppColors.pureWhite.withValues(alpha: 0.14)
        : (isDark ? AppColors.darkSurfaceHigh : AppColors.navySoft);
    final activeBg = onDark
        ? AppColors.pureWhite
        : (isDark ? AppColors.tealBright : AppColors.navyPrimary);
    final activeFg = onDark
        ? AppColors.navyPrimary
        : (isDark ? AppColors.navyDeep : AppColors.pureWhite);
    final inactiveFg = onDark
        ? AppColors.pureWhite.withValues(alpha: 0.85)
        : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary);

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(
          color: onDark
              ? AppColors.pureWhite.withValues(alpha: 0.22)
              : (isDark ? AppColors.darkBorder : AppColors.borderLight),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final lang in AppLanguage.values)
            GestureDetector(
              onTap: () {
                service.setLanguage(lang);
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(AppStrings(lang).languageChanged(lang)),
                      duration: const Duration(seconds: 2),
                    ),
                  );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: current == lang ? activeBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  lang == AppLanguage.english ? 'EN' : 'தமிழ்',
                  style: TextStyle(
                    color: current == lang ? activeFg : inactiveFg,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

void showLanguagePickerSheet(BuildContext context) {
  final service = context.lang;

  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
      final colorScheme = Theme.of(sheetContext).colorScheme;
      final textTheme = Theme.of(sheetContext).textTheme;
      final l10n = service.strings;

      return Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadii.xl),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              12,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color:
                          isDark ? AppColors.darkBorder : AppColors.borderLight,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md + 4),
                Text(l10n.languageSettings, style: textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(l10n.chooseLanguageSubtitle, style: textTheme.bodySmall),
                const SizedBox(height: AppSpacing.md),
                for (final lang in AppLanguage.values) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: service.language == lang
                          ? (isDark
                              ? AppColors.tealBright.withValues(alpha: 0.16)
                              : AppColors.tealSoft)
                          : (isDark
                              ? AppColors.darkSurfaceHigh
                              : AppColors.offWhiteCanvas),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        onTap: () {
                          service.setLanguage(lang);
                          Navigator.of(sheetContext).pop();
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppStrings(lang).languageChanged(lang),
                                ),
                              ),
                            );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(
                              color: service.language == lang
                                  ? AppColors.tealPrimary
                                  : (isDark
                                      ? AppColors.darkBorder
                                      : AppColors.borderLight),
                              width: service.language == lang ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: service.language == lang
                                      ? AppColors.tealPrimary
                                      : (isDark
                                          ? AppColors.darkSurface
                                          : AppColors.navySoft),
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.sm),
                                ),
                                child: Center(
                                  child: Text(
                                    lang.shortLabel,
                                    style: TextStyle(
                                      color: service.language == lang
                                          ? AppColors.pureWhite
                                          : (isDark
                                              ? AppColors.tealBright
                                              : AppColors.navyPrimary),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      lang.nativeName,
                                      style: textTheme.titleMedium,
                                    ),
                                    Text(
                                      lang.englishName,
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                service.language == lang
                                    ? Icons.check_circle_rounded
                                    : Icons.circle_outlined,
                                color: service.language == lang
                                    ? AppColors.tealPrimary
                                    : colorScheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}
