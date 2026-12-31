import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../services/visit_notes_service.dart';
import '../../widgets/section_header.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.notesService,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  final VisitNotesService notesService;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _followUpReminders = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListenableBuilder(
        listenable: widget.notesService,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xl,
            ),
            children: [
              // Branded Navy & Teal Profile Card
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  boxShadow: isDark ? const [] : AppShadows.heroGlow(),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.pureWhite.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        border: Border.all(
                          color: AppColors.pureWhite.withValues(alpha: 0.25),
                        ),
                      ),
                      child: const Icon(
                        Icons.description_rounded,
                        color: AppColors.pureWhite,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            AppConstants.appName,
                            style: TextStyle(
                              color: AppColors.pureWhite,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Version ${AppConstants.appVersion} • Android',
                            style: TextStyle(
                              color: AppColors.tealContainer
                                  .withValues(alpha: 0.92),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(title: 'Preferences'),
              const SizedBox(height: AppSpacing.sm + 4),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  border: Border.all(
                    color:
                        isDark ? AppColors.darkBorder : AppColors.borderLight,
                  ),
                  boxShadow: AppShadows.softCard(isDark: isDark),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 6,
                        ),
                        secondary: _IconBadge(
                          icon: Icons.dark_mode_rounded,
                          color: isDark
                              ? AppColors.tealBright
                              : AppColors.navyPrimary,
                          isDark: isDark,
                        ),
                        title: Text(
                          'Dark Mode',
                          style: textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          'Navy, white & teal light theme is default',
                          style: textTheme.bodySmall,
                        ),
                        value: widget.isDarkMode,
                        onChanged: widget.onThemeChanged,
                      ),
                      const Divider(),
                      SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 6,
                        ),
                        secondary: _IconBadge(
                          icon: Icons.notifications_active_rounded,
                          color: isDark
                              ? AppColors.tealBright
                              : AppColors.tealPrimary,
                          isDark: isDark,
                        ),
                        title: Text(
                          'Follow-up Reminders',
                          style: textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          'Highlight pending action items',
                          style: textTheme.bodySmall,
                        ),
                        value: _followUpReminders,
                        onChanged: (value) {
                          setState(() => _followUpReminders = value);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(title: 'Workspace Summary'),
              const SizedBox(height: AppSpacing.sm + 4),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  border: Border.all(
                    color:
                        isDark ? AppColors.darkBorder : AppColors.borderLight,
                  ),
                  boxShadow: AppShadows.softCard(isDark: isDark),
                ),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 4,
                      ),
                      leading: _IconBadge(
                        icon: Icons.sticky_note_2_rounded,
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.navyPrimary,
                        isDark: isDark,
                      ),
                      title: Text(
                        'Saved Visit Notes',
                        style: textTheme.titleSmall,
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceHigh
                              : AppColors.tealSoft,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Text(
                          '${widget.notesService.totalCount}',
                          style: textTheme.titleSmall?.copyWith(
                            color: isDark
                                ? AppColors.tealBright
                                : AppColors.tealDark,
                          ),
                        ),
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 4,
                      ),
                      leading: _IconBadge(
                        icon: Icons.storage_rounded,
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.tealPrimary,
                        isDark: isDark,
                      ),
                      title: Text('Storage Mode', style: textTheme.titleSmall),
                      subtitle: Text(
                        'In-memory starter data (ready for local DB)',
                        style: textTheme.bodySmall,
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 4,
                      ),
                      leading: _IconBadge(
                        icon: Icons.android_rounded,
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.navyPrimary,
                        isDark: isDark,
                      ),
                      title: Text('Package ID', style: textTheme.titleSmall),
                      subtitle: Text(
                        AppConstants.packageId,
                        style: textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({
    required this.icon,
    required this.color,
    required this.isDark,
  });

  final IconData icon;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.16 : 0.10),
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}
