import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../routes/app_routes.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.privacyPolicyTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          // Privacy Hero Banner
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(AppRadii.xl),
              boxShadow: isDark ? const [] : AppShadows.heroGlow(),
            ),
            child: Padding(
              padding: AppSpacing.cardPaddingLg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.tealBright.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                        child: const Icon(
                          Icons.shield_rounded,
                          color: AppColors.tealContainer,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.privacyBadgeTitle,
                              style: const TextStyle(
                                color: AppColors.pureWhite,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.privacyLastUpdated,
                              style: TextStyle(
                                color:
                                    AppColors.pureWhite.withValues(alpha: 0.78),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.privacyHeroBody,
                    style: TextStyle(
                      color: AppColors.pureWhite.withValues(alpha: 0.90),
                      fontSize: 13.5,
                      height: 1.48,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          _PolicySectionCard(
            number: '1',
            icon: Icons.storage_rounded,
            title: l10n.policySection1Title,
            body: l10n.policySection1Body,
          ),
          const SizedBox(height: 12),
          _PolicySectionCard(
            number: '2',
            icon: Icons.block_rounded,
            title: l10n.policySection2Title,
            body: l10n.policySection2Body,
          ),
          const SizedBox(height: 12),
          _PolicySectionCard(
            number: '3',
            icon: Icons.lock_rounded,
            title: l10n.policySection3Title,
            body: l10n.policySection3Body,
          ),
          const SizedBox(height: 12),
          _PolicySectionCard(
            number: '4',
            icon: Icons.delete_sweep_rounded,
            title: l10n.policySection4Title,
            body: l10n.policySection4Body,
          ),
          const SizedBox(height: 12),
          _PolicySectionCard(
            number: '5',
            icon: Icons.public_rounded,
            title: l10n.policySection5Title,
            body: l10n.policySection5Body,
          ),
          const SizedBox(height: 12),
          _PolicySectionCard(
            number: '6',
            icon: Icons.support_agent_rounded,
            title: l10n.policySection6Title,
            body: l10n.policySection6Body,
          ),
          const SizedBox(height: AppSpacing.lg),

          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.check_circle_rounded),
            label: Text(l10n.acknowledgeAndClose),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.about),
            icon: const Icon(Icons.info_outline_rounded),
            label: Text(l10n.aboutAppTitle),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '${AppConstants.appName} • ${AppConstants.packageId}',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _PolicySectionCard extends StatelessWidget {
  const _PolicySectionCard({
    required this.number,
    required this.icon,
    required this.title,
    required this.body,
  });

  final String number;
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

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
        padding: AppSpacing.cardPaddingLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color:
                        isDark ? AppColors.darkSurfaceHigh : AppColors.tealSoft,
                    borderRadius: BorderRadius.circular(AppRadii.xs),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: isDark ? AppColors.tealBright : AppColors.tealDark,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '$number. $title',
                    style: textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              body,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.52,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
