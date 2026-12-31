import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 44,
    this.onDark = false,
  });

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.28;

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
              gradient: onDark
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.pureWhite.withValues(alpha: 0.24),
                        AppColors.tealBright.withValues(alpha: 0.30),
                      ],
                    )
                  : const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.navyDeep,
                        AppColors.navyPrimary,
                        AppColors.tealPrimary,
                      ],
                    ),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: onDark
                    ? AppColors.pureWhite.withValues(alpha: 0.32)
                    : AppColors.pureWhite.withValues(alpha: 0.14),
                width: 1.2,
              ),
              boxShadow: onDark
                  ? const []
                  : [
                      BoxShadow(
                        color: AppColors.navyPrimary.withValues(alpha: 0.20),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Center(
              child: Icon(
                Icons.description_rounded,
                size: size * 0.54,
                color: AppColors.pureWhite,
              ),
            ),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: size * 0.36,
              height: size * 0.36,
              decoration: BoxDecoration(
                color: AppColors.tealBright,
                shape: BoxShape.circle,
                border: Border.all(
                  color: onDark ? AppColors.navyPrimary : AppColors.pureWhite,
                  width: size * 0.05,
                ),
              ),
              child: Icon(
                Icons.check_rounded,
                size: size * 0.22,
                color: AppColors.navyDeep,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
