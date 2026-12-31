import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../routes/app_routes.dart';
import '../../services/accessibility_service.dart';
import '../../services/auth_service.dart';
import '../../services/document_checklist_service.dart';
import '../../services/favorites_service.dart';
import '../../services/notifications_service.dart';
import '../../services/visit_notes_service.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/language_switcher.dart';
import '../../widgets/profile_avatar.dart';
import '../../widgets/section_header.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.notesService,
    required this.checklistService,
    required this.favoritesService,
    required this.notificationsService,
    required this.authService,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  final VisitNotesService notesService;
  final DocumentChecklistService checklistService;
  final FavoritesService favoritesService;
  final NotificationsService notificationsService;
  final AuthService authService;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _followUpReminders = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appLang = context.lang.language;
    final a11y = context.accessibility;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navSettings),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.md),
            child: Center(child: LanguageSwitcherPill()),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          widget.notesService,
          widget.checklistService,
          widget.favoritesService,
          widget.notificationsService,
          widget.authService,
        ]),
        builder: (context, _) {
          final currentUser = widget.authService.currentUser;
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
                    const AppLogo(size: 56, onDark: true),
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
              SectionHeader(title: l10n.account),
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
                child: Padding(
                  padding: AppSpacing.cardPaddingLg,
                  child: currentUser != null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                ProfileAvatar(
                                  initials: currentUser.initials,
                                  presetIndex: currentUser.avatarPresetIndex,
                                  size: 50,
                                  showBorder: false,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        currentUser.fullName,
                                        style: textTheme.titleMedium,
                                      ),
                                      Text(
                                        currentUser.email,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.bodySmall,
                                      ),
                                      Text(
                                        '+91 ${currentUser.mobileNumber}',
                                        style: textTheme.bodySmall?.copyWith(
                                          color: isDark
                                              ? AppColors.tealBright
                                              : AppColors.tealDark,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: () => Navigator.of(context)
                                        .pushNamed(AppRoutes.profile),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: isDark
                                          ? AppColors.tealBright
                                          : AppColors.tealPrimary,
                                      foregroundColor: isDark
                                          ? AppColors.navyDeep
                                          : AppColors.pureWhite,
                                    ),
                                    icon: const Icon(
                                      Icons.person_rounded,
                                      size: 19,
                                    ),
                                    label: const Text('View Profile'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      widget.authService.logout();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content:
                                              Text('Signed out successfully.'),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.logout_rounded,
                                      size: 19,
                                    ),
                                    label: const Text('Sign Out'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Sign in to manage your profile',
                              style: textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Access login, registration, profile editing, and language settings.',
                              style: textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: () => Navigator.of(context)
                                        .pushNamed(AppRoutes.login),
                                    icon: const Icon(
                                      Icons.login_rounded,
                                      size: 18,
                                    ),
                                    label: Text(l10n.signIn),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => Navigator.of(context)
                                        .pushNamed(AppRoutes.register),
                                    icon: const Icon(
                                      Icons.person_add_alt_1_rounded,
                                      size: 18,
                                    ),
                                    label: Text(l10n.register),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton(
                                  onPressed: () => Navigator.of(context)
                                      .pushNamed(AppRoutes.profile),
                                  child: Text(l10n.openProfile),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.of(context)
                                      .pushNamed(AppRoutes.forgotPassword),
                                  child: Text(l10n.forgotPassword),
                                ),
                              ],
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(title: l10n.preferences),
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
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 6,
                        ),
                        onTap: () => Navigator.of(context)
                            .pushNamed(AppRoutes.accessibility),
                        leading: _IconBadge(
                          icon: Icons.accessibility_new_rounded,
                          color: isDark
                              ? AppColors.tealBright
                              : AppColors.navyPrimary,
                          isDark: isDark,
                        ),
                        title: Text(
                          l10n.accessibilityTitle,
                          style: textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          l10n.accessibilitySub,
                          style: textTheme.bodySmall,
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurfaceHigh
                                : AppColors.tealSoft,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Text(
                            '${a11y.textScalePercent}%',
                            style: textTheme.labelSmall?.copyWith(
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
                          vertical: 6,
                        ),
                        onTap: () => showLanguagePickerSheet(context),
                        leading: _IconBadge(
                          icon: Icons.language_rounded,
                          color: isDark
                              ? AppColors.tealBright
                              : AppColors.tealPrimary,
                          isDark: isDark,
                        ),
                        title: Text(
                          l10n.appLanguage,
                          style: textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          '${appLang.nativeName} (${appLang.englishName})',
                          style: textTheme.bodySmall,
                        ),
                        trailing: const LanguageSwitcherPill(),
                      ),
                      const Divider(),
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
                          l10n.darkMode,
                          style: textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          l10n.darkModeSub,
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
                          l10n.followUpReminders,
                          style: textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          l10n.followUpRemindersSub,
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
              SectionHeader(title: l10n.workspaceSummary),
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
                        l10n.savedVisitNotes,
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
                      onTap: () => Navigator.of(context)
                          .pushNamed(AppRoutes.notifications),
                      leading: _IconBadge(
                        icon: Icons.notifications_active_rounded,
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.navyPrimary,
                        isDark: isDark,
                      ),
                      title: Text(
                        l10n.notificationCentreTitle,
                        style: textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        '${widget.notificationsService.unreadCount} unread reminders & updates',
                        style: textTheme.bodySmall,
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
                          '${widget.notificationsService.unreadCount}',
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
                      onTap: () => Navigator.of(context)
                          .pushNamed(AppRoutes.savedServices),
                      leading: _IconBadge(
                        icon: Icons.favorite_rounded,
                        color: const Color(0xFFE11D48),
                        isDark: isDark,
                      ),
                      title: Text(
                        l10n.savedServicesTitle,
                        style: textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        'View and manage your favourite services',
                        style: textTheme.bodySmall,
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceHigh
                              : const Color(0xFFFFE4E6),
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Text(
                          '${widget.favoritesService.count}',
                          style: textTheme.titleSmall?.copyWith(
                            color: const Color(0xFFE11D48),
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
                        icon: Icons.fact_check_rounded,
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.tealPrimary,
                        isDark: isDark,
                      ),
                      title: Text(
                        l10n.documentsCollected,
                        style: textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        '${widget.checklistService.startedServicesCount} service checklists started',
                        style: textTheme.bodySmall,
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceHigh
                              : AppColors.navySoft,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Text(
                          '${widget.checklistService.totalCollectedDocuments}',
                          style: textTheme.titleSmall?.copyWith(
                            color: isDark
                                ? AppColors.tealBright
                                : AppColors.navyPrimary,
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
                      title: Text(l10n.storageMode, style: textTheme.titleSmall),
                      subtitle: Text(
                        l10n.storageModeSub,
                        style: textTheme.bodySmall,
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceHigh
                              : AppColors.tealSoft,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Text(
                          'SQLite',
                          style: textTheme.labelSmall?.copyWith(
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
                        icon: Icons.android_rounded,
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.navyPrimary,
                        isDark: isDark,
                      ),
                      title: Text(l10n.packageId, style: textTheme.titleSmall),
                      subtitle: Text(
                        AppConstants.packageId,
                        style: textTheme.bodySmall,
                      ),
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
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRoutes.about),
                      leading: _IconBadge(
                        icon: Icons.info_rounded,
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.navyPrimary,
                        isDark: isDark,
                      ),
                      title: Text(
                        l10n.aboutAppTitle,
                        style: textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        l10n.aboutAppSub,
                        style: textTheme.bodySmall,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 4,
                      ),
                      onTap: () => Navigator.of(context)
                          .pushNamed(AppRoutes.privacyPolicy),
                      leading: _IconBadge(
                        icon: Icons.privacy_tip_rounded,
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.tealPrimary,
                        isDark: isDark,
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
