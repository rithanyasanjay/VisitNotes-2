import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../routes/app_routes.dart';
import '../../services/accessibility_service.dart';
import '../../widgets/section_header.dart';

class AccessibilitySettingsScreen extends StatelessWidget {
  const AccessibilitySettingsScreen({
    super.key,
    required this.accessibilityService,
  });

  final AccessibilityService accessibilityService;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.accessibilityTitle),
        actions: [
          ListenableBuilder(
            listenable: accessibilityService,
            builder: (context, _) {
              if (!accessibilityService.hasCustomSettings) {
                return const SizedBox.shrink();
              }
              return TextButton(
                onPressed: () {
                  accessibilityService.resetDefaults();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.accessibilityResetDone)),
                  );
                },
                child: Text(l10n.reset),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: accessibilityService,
        builder: (context, _) {
          final scale = accessibilityService.textScale;
          final percent = accessibilityService.textScalePercent;
          final largeButtons = accessibilityService.largeButtons;
          final boldText = accessibilityService.boldText;
          final highContrast = accessibilityService.highContrast;

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xl,
            ),
            children: [
              // Live Preview Card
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  AppColors.pureWhite.withValues(alpha: 0.16),
                              borderRadius:
                                  BorderRadius.circular(AppRadii.pill),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.accessibility_new_rounded,
                                  size: 15,
                                  color: AppColors.tealContainer,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l10n.livePreview,
                                  style: const TextStyle(
                                    color: AppColors.pureWhite,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.tealBright,
                              borderRadius:
                                  BorderRadius.circular(AppRadii.pill),
                            ),
                            child: Text(
                              '$percent%',
                              style: const TextStyle(
                                color: AppColors.navyDeep,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        l10n.previewHeadline,
                        style: const TextStyle(
                          color: AppColors.pureWhite,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.previewBody,
                        style: TextStyle(
                          color: AppColors.pureWhite.withValues(alpha: 0.90),
                          fontSize: 13.5,
                          fontWeight:
                              boldText ? FontWeight.w700 : FontWeight.w400,
                          height: 1.48,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${l10n.sampleButton} • $percent%',
                                  ),
                                ),
                              );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.pureWhite,
                            foregroundColor: AppColors.navyPrimary,
                          ),
                          icon: Icon(
                            Icons.check_circle_rounded,
                            size: largeButtons ? 24 : 20,
                            color: AppColors.tealDark,
                          ),
                          label: Text(l10n.sampleButton),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Font Size Slider & Presets
              SectionHeader(
                title: l10n.fontSize,
                subtitle: l10n.fontSizeSub,
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  border: Border.all(
                    color: highContrast
                        ? (isDark
                            ? AppColors.tealBright
                            : AppColors.navyPrimary)
                        : (isDark
                            ? AppColors.darkBorder
                            : AppColors.borderLight),
                    width: highContrast ? 1.6 : 1,
                  ),
                  boxShadow: AppShadows.softCard(isDark: isDark),
                ),
                child: Padding(
                  padding: AppSpacing.cardPaddingLg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Text(
                            'A',
                            style: textTheme.titleMedium?.copyWith(
                              fontSize: 15,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Expanded(
                            child: Slider(
                              value: scale,
                              min: AccessibilityService.minScale,
                              max: AccessibilityService.maxScale,
                              divisions: 13,
                              label: '$percent%',
                              activeColor: isDark
                                  ? AppColors.tealBright
                                  : AppColors.tealPrimary,
                              onChanged: (value) =>
                                  accessibilityService.setTextScale(value),
                            ),
                          ),
                          Text(
                            'A',
                            style: textTheme.headlineMedium?.copyWith(
                              fontSize: 26,
                              color: isDark
                                  ? AppColors.tealBright
                                  : AppColors.navyPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final preset in AccessibilityService.presets)
                            ChoiceChip(
                              label: Text(
                                '${l10n.sizePresetLabel(preset.keyName)} (${(preset.scale * 100).round()}%)',
                              ),
                              selected: (scale - preset.scale).abs() < 0.03,
                              showCheckmark: false,
                              onSelected: (_) => accessibilityService
                                  .setTextScale(preset.scale),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Readable Text & Controls
              SectionHeader(title: l10n.readability),
              const SizedBox(height: AppSpacing.sm + 4),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  border: Border.all(
                    color: highContrast
                        ? (isDark
                            ? AppColors.tealBright
                            : AppColors.navyPrimary)
                        : (isDark
                            ? AppColors.darkBorder
                            : AppColors.borderLight),
                    width: highContrast ? 1.6 : 1,
                  ),
                  boxShadow: AppShadows.softCard(isDark: isDark),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 8,
                      ),
                      secondary: _A11yIconBadge(
                        icon: Icons.format_bold_rounded,
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.navyPrimary,
                        isDark: isDark,
                        large: largeButtons,
                      ),
                      title: Text(l10n.boldTextTitle, style: textTheme.titleSmall),
                      subtitle: Text(l10n.boldTextSub, style: textTheme.bodySmall),
                      value: boldText,
                      onChanged: (value) =>
                          accessibilityService.setBoldText(value),
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 8,
                      ),
                      secondary: _A11yIconBadge(
                        icon: Icons.contrast_rounded,
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.tealPrimary,
                        isDark: isDark,
                        large: largeButtons,
                      ),
                      title: Text(
                        l10n.highContrastTitle,
                        style: textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        l10n.highContrastSub,
                        style: textTheme.bodySmall,
                      ),
                      value: highContrast,
                      onChanged: (value) =>
                          accessibilityService.setHighContrast(value),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Large Buttons & Icons
              SectionHeader(title: l10n.controlsAndIcons),
              const SizedBox(height: AppSpacing.sm + 4),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  border: Border.all(
                    color: highContrast
                        ? (isDark
                            ? AppColors.tealBright
                            : AppColors.navyPrimary)
                        : (isDark
                            ? AppColors.darkBorder
                            : AppColors.borderLight),
                    width: highContrast ? 1.6 : 1,
                  ),
                  boxShadow: AppShadows.softCard(isDark: isDark),
                ),
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 10,
                  ),
                  secondary: _A11yIconBadge(
                    icon: Icons.touch_app_rounded,
                    color: isDark ? AppColors.tealBright : AppColors.tealDark,
                    isDark: isDark,
                    large: largeButtons,
                  ),
                  title: Text(
                    l10n.largeButtonsTitle,
                    style: textTheme.titleSmall,
                  ),
                  subtitle: Text(
                    l10n.largeButtonsSub,
                    style: textTheme.bodySmall,
                  ),
                  value: largeButtons,
                  onChanged: (value) =>
                      accessibilityService.setLargeButtons(value),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Easy Navigation Hub (Large one-tap buttons)
              SectionHeader(
                title: l10n.easyNavigation,
                subtitle: l10n.easyNavigationSub,
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              _QuickNavButton(
                icon: Icons.search_rounded,
                label: l10n.searchServicesTitle,
                large: largeButtons,
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.searchServices),
              ),
              const SizedBox(height: 10),
              _QuickNavButton(
                icon: Icons.account_balance_rounded,
                label: l10n.govOfficesTitle,
                large: largeButtons,
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.officesDirectory),
              ),
              const SizedBox(height: 10),
              _QuickNavButton(
                icon: Icons.favorite_rounded,
                label: l10n.savedServicesTitle,
                large: largeButtons,
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.savedServices),
              ),
              const SizedBox(height: 10),
              _QuickNavButton(
                icon: Icons.notifications_active_rounded,
                label: l10n.notificationCentreTitle,
                large: largeButtons,
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.notifications),
              ),
              const SizedBox(height: 10),
              _QuickNavButton(
                icon: Icons.person_rounded,
                label: l10n.myProfile,
                large: largeButtons,
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.profile),
              ),
              const SizedBox(height: AppSpacing.lg),

              OutlinedButton.icon(
                onPressed: accessibilityService.hasCustomSettings
                    ? () {
                        accessibilityService.resetDefaults();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.accessibilityResetDone)),
                        );
                      }
                    : null,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(l10n.resetDefaults),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _A11yIconBadge extends StatelessWidget {
  const _A11yIconBadge({
    required this.icon,
    required this.color,
    required this.isDark,
    required this.large,
  });

  final IconData icon;
  final Color color;
  final bool isDark;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final dim = large ? 48.0 : 40.0;
    return Container(
      width: dim,
      height: dim,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Icon(icon, size: large ? 26 : 21, color: color),
    );
  }
}

class _QuickNavButton extends StatelessWidget {
  const _QuickNavButton({
    required this.icon,
    required this.label,
    required this.large,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool large;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: Size(double.infinity, large ? 62 : 54),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        alignment: Alignment.centerLeft,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: large ? 26 : 22,
            color: isDark ? AppColors.tealBright : AppColors.tealPrimary,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: textTheme.titleSmall?.copyWith(
                fontSize: large ? 16 : 15,
              ),
            ),
          ),
          Icon(
            Icons.arrow_forward_rounded,
            size: large ? 22 : 19,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
