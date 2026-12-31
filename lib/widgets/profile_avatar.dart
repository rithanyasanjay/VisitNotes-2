import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

class AvatarPreset {
  const AvatarPreset({
    required this.label,
    required this.colors,
    this.icon,
  });

  final String label;
  final List<Color> colors;
  final IconData? icon;
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.initials,
    this.presetIndex = 0,
    this.size = 76,
    this.showBorder = true,
    this.onEditTap,
  });

  static const List<AvatarPreset> presets = [
    AvatarPreset(
      label: 'Initials',
      colors: [AppColors.tealDark, AppColors.tealBright],
    ),
    AvatarPreset(
      label: 'Citizen',
      colors: [AppColors.navyPrimary, AppColors.tealPrimary],
      icon: Icons.person_rounded,
    ),
    AvatarPreset(
      label: 'Professional',
      colors: [AppColors.navyDeep, AppColors.navyMedium],
      icon: Icons.business_center_rounded,
    ),
    AvatarPreset(
      label: 'Scholar',
      colors: [AppColors.tealPrimary, Color(0xFF0E7490)],
      icon: Icons.school_rounded,
    ),
    AvatarPreset(
      label: 'Verified',
      colors: [Color(0xFF1E3A8A), AppColors.tealDark],
      icon: Icons.verified_user_rounded,
    ),
    AvatarPreset(
      label: 'Civic',
      colors: [AppColors.navyMedium, AppColors.tealBright],
      icon: Icons.account_balance_rounded,
    ),
  ];

  final String initials;
  final int presetIndex;
  final double size;
  final bool showBorder;
  final VoidCallback? onEditTap;

  @override
  Widget build(BuildContext context) {
    final safeIndex = presetIndex.clamp(0, presets.length - 1);
    final preset = presets[safeIndex];

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: preset.colors,
              ),
              shape: BoxShape.circle,
              border: showBorder
                  ? Border.all(
                      color: AppColors.pureWhite.withValues(alpha: 0.85),
                      width: size >= 64 ? 3 : 2,
                    )
                  : null,
              boxShadow: [
                BoxShadow(
                  color: AppColors.navyPrimary.withValues(alpha: 0.20),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Center(
              child: preset.icon != null
                  ? Icon(
                      preset.icon,
                      size: size * 0.48,
                      color: AppColors.pureWhite,
                    )
                  : Text(
                      initials,
                      style: TextStyle(
                        color: AppColors.pureWhite,
                        fontSize: size * 0.34,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
            ),
          ),
          if (onEditTap != null)
            Positioned(
              right: -2,
              bottom: -2,
              child: GestureDetector(
                onTap: onEditTap,
                child: Container(
                  width: size * 0.34,
                  height: size * 0.34,
                  decoration: BoxDecoration(
                    color: AppColors.pureWhite,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.tealPrimary,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.navyPrimary.withValues(alpha: 0.16),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.camera_alt_rounded,
                    size: size * 0.18,
                    color: AppColors.navyPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
