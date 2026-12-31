import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/form_validators.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/document_checklist_service.dart';
import '../../services/visit_notes_service.dart';
import '../../widgets/profile_avatar.dart';
import '../../widgets/section_header.dart';
import '../auth/auth_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.authService,
    required this.notesService,
    required this.checklistService,
  });

  final AuthService authService;
  final VisitNotesService notesService;
  final DocumentChecklistService checklistService;

  void _showAvatarPicker(BuildContext context, AuthUser user) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
        final colorScheme = Theme.of(sheetContext).colorScheme;
        final textTheme = Theme.of(sheetContext).textTheme;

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
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.borderLight,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md + 4),
                  Text('Choose Profile Picture', style: textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Select a monogram or icon avatar style',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md + 2),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: ProfileAvatar.presets.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.92,
                    ),
                    itemBuilder: (context, index) {
                      final isSelected = user.avatarPresetIndex == index;
                      return GestureDetector(
                        onTap: () {
                          authService.updateAvatar(index);
                          Navigator.of(sheetContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Profile picture updated.'),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? (isDark
                                    ? AppColors.tealBright
                                        .withValues(alpha: 0.16)
                                    : AppColors.tealSoft)
                                : (isDark
                                    ? AppColors.darkSurfaceHigh
                                    : AppColors.offWhiteCanvas),
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.tealPrimary
                                  : Colors.transparent,
                              width: 1.8,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ProfileAvatar(
                                initials: user.initials,
                                presetIndex: index,
                                size: 52,
                                showBorder: isSelected,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                ProfileAvatar.presets[index].label,
                                style: textTheme.labelSmall?.copyWith(
                                  color: isSelected
                                      ? (isDark
                                          ? AppColors.tealBright
                                          : AppColors.tealDark)
                                      : colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showEditProfileSheet(BuildContext context, AuthUser user) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditProfileSheet(
        user: user,
        authService: authService,
      ),
    );
  }

  void _showLanguageSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
        final colorScheme = Theme.of(sheetContext).colorScheme;
        final textTheme = Theme.of(sheetContext).textTheme;
        final currentLang = authService.selectedLanguage;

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
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.borderLight,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md + 4),
                  Text('Language Settings', style: textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Choose your preferred display language',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (final lang in AuthService.supportedLanguages) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Material(
                        color: lang.name == currentLang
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
                            authService.setLanguage(lang.name);
                            Navigator.of(sheetContext).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Language updated to ${lang.name}.',
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(AppRadii.md),
                              border: Border.all(
                                color: lang.name == currentLang
                                    ? AppColors.tealPrimary
                                    : (isDark
                                        ? AppColors.darkBorder
                                        : AppColors.borderLight),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lang.nativeName,
                                        style: textTheme.titleSmall,
                                      ),
                                      Text(
                                        lang.name,
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  lang.name == currentLang
                                      ? Icons.check_circle_rounded
                                      : Icons.circle_outlined,
                                  color: lang.name == currentLang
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

  void _confirmLogout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: AppColors.errorContainer,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.logout_rounded,
            color: AppColors.error,
          ),
        ),
        title: const Text('Log out of Visit Notes?'),
        content: const Text(
          'Your saved document checklists on this device will remain safe.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.pureWhite,
            ),
            onPressed: () {
              authService.logout();
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Logged out successfully.')),
              );
            },
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          ListenableBuilder(
            listenable: authService,
            builder: (context, _) {
              final user = authService.currentUser;
              if (user == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: IconButton(
                  tooltip: 'Edit profile',
                  onPressed: () => _showEditProfileSheet(context, user),
                  icon: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceHigh
                          : AppColors.tealSoft,
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    child: Icon(
                      Icons.edit_rounded,
                      size: 19,
                      color: isDark ? AppColors.tealBright : AppColors.tealDark,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          authService,
          notesService,
          checklistService,
        ]),
        builder: (context, _) {
          final user = authService.currentUser;
          final langOption = authService.selectedLanguageOption;

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xl,
            ),
            children: [
              // Navy-to-Teal Profile Hero Card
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
                      right: -30,
                      top: -30,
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
                          ProfileAvatar(
                            initials: user?.initials ?? 'G',
                            presetIndex: user?.avatarPresetIndex ?? 1,
                            size: 86,
                            onEditTap: user == null
                                ? null
                                : () => _showAvatarPicker(context, user),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            user?.fullName ?? 'Guest Visitor',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.pureWhite,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.35,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user?.email ?? 'Sign in to personalize your profile',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color:
                                  AppColors.pureWhite.withValues(alpha: 0.84),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (user != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              '+91 ${user.mobileNumber}',
                              style: const TextStyle(
                                color: AppColors.tealContainer,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md + 2),
                          Row(
                            children: [
                              _ProfileMiniStat(
                                value: '${notesService.totalCount}',
                                label: 'Visit Notes',
                              ),
                              const SizedBox(width: 10),
                              _ProfileMiniStat(
                                value:
                                    '${checklistService.totalCollectedDocuments}',
                                label: 'Docs Ready',
                              ),
                              const SizedBox(width: 10),
                              _ProfileMiniStat(
                                value: langOption.code.toUpperCase(),
                                label: 'Language',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              if (user == null) ...[
                // Guest CTA Card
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Set up your citizen profile',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Sign in or create an account to save your name, email, mobile number, and custom profile picture.',
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () => Navigator.of(context)
                                    .pushNamed(AppRoutes.login),
                                icon: const Icon(Icons.login_rounded, size: 18),
                                label: const Text('Sign In'),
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
                                label: const Text('Register'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ] else ...[
                // Personal Details Card
                SectionHeader(
                  title: 'Personal Information',
                  actionLabel: 'Edit',
                  onAction: () => _showEditProfileSheet(context, user),
                ),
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
                    child: Column(
                      children: [
                        _ProfileInfoRow(
                          icon: Icons.badge_rounded,
                          label: 'Full Name',
                          value: user.fullName,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(),
                        ),
                        _ProfileInfoRow(
                          icon: Icons.email_rounded,
                          label: 'Email Address',
                          value: user.email,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(),
                        ),
                        _ProfileInfoRow(
                          icon: Icons.phone_android_rounded,
                          label: 'Mobile Number',
                          value: '+91 ${user.mobileNumber}',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: () => _showEditProfileSheet(context, user),
                  style: FilledButton.styleFrom(
                    backgroundColor: isDark
                        ? AppColors.tealBright
                        : AppColors.tealPrimary,
                    foregroundColor:
                        isDark ? AppColors.navyDeep : AppColors.pureWhite,
                  ),
                  icon: const Icon(Icons.edit_rounded, size: 19),
                  label: const Text('Edit Profile'),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],

              // Language Settings Card (works for both signed-in and guest)
              const SectionHeader(title: 'Language Settings'),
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
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 8,
                    ),
                    onTap: () => _showLanguageSheet(context),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceHigh
                            : AppColors.tealSoft,
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                      ),
                      child: Icon(
                        Icons.language_rounded,
                        size: 22,
                        color:
                            isDark ? AppColors.tealBright : AppColors.tealDark,
                      ),
                    ),
                    title: Text('App Language', style: textTheme.titleSmall),
                    subtitle: Text(
                      '${langOption.nativeName} (${langOption.name})',
                      style: textTheme.bodySmall,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurfaceHigh
                                : AppColors.navySoft,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Text(
                            'Change',
                            style: textTheme.labelSmall?.copyWith(
                              color: isDark
                                  ? AppColors.tealBright
                                  : AppColors.navyPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              if (user != null) ...[
                OutlinedButton.icon(
                  onPressed: () => _confirmLogout(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: BorderSide(
                      color: AppColors.error.withValues(alpha: 0.40),
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 19),
                  label: const Text('Log Out'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ProfileMiniStat extends StatelessWidget {
  const _ProfileMiniStat({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.pureWhite.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: AppColors.pureWhite.withValues(alpha: 0.18),
          ),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: AppColors.pureWhite,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.pureWhite.withValues(alpha: 0.80),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurfaceHigh : AppColors.navySoft,
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
          child: Icon(
            icon,
            size: 19,
            color: isDark ? AppColors.tealBright : AppColors.navyPrimary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: textTheme.labelSmall),
              const SizedBox(height: 2),
              Text(
                value,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({
    required this.user,
    required this.authService,
  });

  final AuthUser user;
  final AuthService authService;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _mobileController;
  late int _selectedAvatar;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.fullName);
    _emailController = TextEditingController(text: widget.user.email);
    _mobileController = TextEditingController(text: widget.user.mobileNumber);
    _selectedAvatar = widget.user.avatarPresetIndex;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final result = widget.authService.updateProfile(
      fullName: _nameController.text,
      email: _emailController.text,
      mobileNumber: _mobileController.text,
      avatarPresetIndex: _selectedAvatar,
    );

    if (!result.success) {
      setState(() => _errorMessage = result.message);
      return;
    }

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadii.xl),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            12,
            AppSpacing.lg,
            AppSpacing.lg + bottomInset,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                Text('Edit Profile', style: textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  'Update your profile picture and contact details',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                if (_errorMessage != null) ...[
                  AuthErrorBanner(message: _errorMessage!),
                  const SizedBox(height: AppSpacing.md),
                ],
                SizedBox(
                  height: 62,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: ProfileAvatar.presets.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final isSelected = _selectedAvatar == index;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedAvatar = index),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.tealPrimary
                                  : Colors.transparent,
                              width: 2.2,
                            ),
                          ),
                          child: ProfileAvatar(
                            initials: widget.user.initials,
                            presetIndex: index,
                            size: 50,
                            showBorder: false,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.md + 2),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  validator: FormValidators.fullName,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.badge_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: FormValidators.email,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: Icon(Icons.email_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  validator: FormValidators.mobile,
                  decoration: const InputDecoration(
                    labelText: 'Mobile Number',
                    prefixIcon: Icon(Icons.phone_android_rounded),
                    prefixText: '+91 ',
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: _saveChanges,
                  style: FilledButton.styleFrom(
                    backgroundColor: isDark
                        ? AppColors.tealBright
                        : AppColors.tealPrimary,
                    foregroundColor:
                        isDark ? AppColors.navyDeep : AppColors.pureWhite,
                  ),
                  icon: const Icon(Icons.save_rounded, size: 19),
                  label: const Text('Save Changes'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
