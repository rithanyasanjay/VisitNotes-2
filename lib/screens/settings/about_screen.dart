import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../routes/app_routes.dart';
import '../../services/database_service.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/section_header.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aboutAppTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          // Branded Navy-to-Teal Hero Card
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(AppRadii.xl),
              boxShadow: isDark ? const [] : AppShadows.heroGlow(),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -36,
                  top: -36,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.tealBright.withValues(alpha: 0.16),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      const AppLogo(size: 76, onDark: true),
                      const SizedBox(height: AppSpacing.md),
                      const Text(
                        AppConstants.appName,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.pureWhite,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.pureWhite.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Text(
                          '${l10n.versionLabel} ${AppConstants.appVersion}',
                          style: const TextStyle(
                            color: AppColors.tealContainer,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.aboutHeroSummary,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.pureWhite.withValues(alpha: 0.88),
                          fontSize: 13.5,
                          height: 1.48,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          SectionHeader(title: l10n.keyHighlights),
          const SizedBox(height: AppSpacing.sm + 4),
          _HighlightTile(
            icon: Icons.category_rounded,
            color: AppColors.navyPrimary,
            title: l10n.aboutFeatureServicesTitle,
            subtitle: l10n.aboutFeatureServicesSub,
          ),
          const SizedBox(height: 10),
          _HighlightTile(
            icon: Icons.checklist_rounded,
            color: AppColors.tealPrimary,
            title: l10n.aboutFeatureGuidesTitle,
            subtitle: l10n.aboutFeatureGuidesSub,
          ),
          const SizedBox(height: 10),
          _HighlightTile(
            icon: Icons.storage_rounded,
            color: AppColors.tealDark,
            title: l10n.aboutFeatureDatabaseTitle,
            subtitle: l10n.aboutFeatureDatabaseSub,
          ),
          const SizedBox(height: 10),
          _HighlightTile(
            icon: Icons.accessibility_new_rounded,
            color: AppColors.navyMedium,
            title: l10n.aboutFeatureA11yTitle,
            subtitle: l10n.aboutFeatureA11ySub,
          ),
          const SizedBox(height: AppSpacing.lg),

          SectionHeader(title: l10n.appInformation),
          const SizedBox(height: AppSpacing.sm + 4),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(AppRadii.lg),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.borderLight,
              ),
              boxShadow: AppShadows.softCard(isDark: isDark),
            ),
            child: Column(
              children: [
                _InfoRow(
                  label: l10n.versionLabel,
                  value: '${AppConstants.appVersion} (Build 1)',
                ),
                const Divider(),
                _InfoRow(
                  label: l10n.packageId,
                  value: AppConstants.packageId,
                ),
                const Divider(),
                _InfoRow(
                  label: l10n.databaseEngineLabel,
                  value: 'SQLite (${AppDatabase.databaseName})',
                ),
                const Divider(),
                _InfoRow(
                  label: l10n.platformLabel,
                  value: 'Android • Flutter Material 3',
                ),
                const Divider(),
                _InfoRow(
                  label: l10n.languagesLabel,
                  value: 'English & தமிழ் (Tamil)',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          SectionHeader(title: l10n.legalAndLinks),
          const SizedBox(height: AppSpacing.sm + 4),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(AppRadii.lg),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.borderLight,
              ),
              boxShadow: AppShadows.softCard(isDark: isDark),
            ),
            child: Column(
              children: [
                ListTile(
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.privacyPolicy),
                  leading: Icon(
                    Icons.privacy_tip_rounded,
                    color:
                        isDark ? AppColors.tealBright : AppColors.tealPrimary,
                  ),
                  title: Text(
                    l10n.privacyPolicyTitle,
                    style: textTheme.titleSmall,
                  ),
                  subtitle: Text(
                    l10n.privacyPolicySub,
                    style: textTheme.bodySmall,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
                const Divider(),
                ListTile(
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.accessibility),
                  leading: Icon(
                    Icons.accessibility_new_rounded,
                    color:
                        isDark ? AppColors.tealBright : AppColors.navyPrimary,
                  ),
                  title: Text(
                    l10n.accessibilityTitle,
                    style: textTheme.titleSmall,
                  ),
                  subtitle: Text(
                    l10n.accessibilitySub,
                    style: textTheme.bodySmall,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Disclaimer Card
          Container(
            padding: AppSpacing.cardPaddingLg,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurfaceHigh : AppColors.navySoft,
              borderRadius: BorderRadius.circular(AppRadii.lg),
              border: Border.all(
                color: isDark
                    ? AppColors.darkBorder
                    : AppColors.navyPrimary.withValues(alpha: 0.14),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 20,
                  color: isDark ? AppColors.tealBright : AppColors.navyPrimary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.disclaimerTitle,
                        style: textTheme.titleSmall?.copyWith(
                          color: isDark
                              ? AppColors.pureWhite
                              : AppColors.navyPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.disclaimerBody,
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          Text(
            '© 2026 ${AppConstants.appName}',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _HighlightTile extends StatelessWidget {
  const _HighlightTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final effectiveColor = isDark ? AppColors.tealBright : color;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.borderLight,
        ),
        boxShadow: AppShadows.softCard(isDark: isDark),
      ),
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: effectiveColor.withValues(alpha: isDark ? 0.18 : 0.12),
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: Icon(icon, color: effectiveColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(subtitle, style: textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 13,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
