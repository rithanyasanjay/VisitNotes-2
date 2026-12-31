import 'package:material_ui/material_ui.dart';

import '../core/localization/app_localizations.dart';
import '../core/theme/app_colors.dart';
import '../models/government_office.dart';

class OfficeMapCard extends StatelessWidget {
  const OfficeMapCard({
    super.key,
    required this.office,
    required this.onGetDirections,
    this.onCopyAddress,
    this.height = 176,
    this.compact = false,
  });

  final GovernmentOffice office;
  final VoidCallback onGetDirections;
  final VoidCallback? onCopyAddress;
  final double height;
  final bool compact;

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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stylized Navy/Teal Vector Map Canvas
            SizedBox(
              height: height,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    painter: _StylizedMapPainter(isDark: isDark),
                  ),
                  // Top-left Coordinates Pill
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkBackground.withValues(alpha: 0.88)
                            : AppColors.pureWhite.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.navyPrimary.withValues(alpha: 0.12),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.gps_fixed_rounded,
                            size: 13,
                            color: AppColors.tealPrimary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            office.coordinatesLabel,
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.pureWhite
                                  : AppColors.navyPrimary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Center Location Pin
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.navyPrimary,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            boxShadow: AppShadows.heroGlow(),
                          ),
                          child: Text(
                            office.categoryLabel,
                            style: const TextStyle(
                              color: AppColors.pureWhite,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.tealPrimary.withValues(alpha: 0.22),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                gradient: AppColors.tealGradient,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.pureWhite,
                                  width: 2.5,
                                ),
                                boxShadow: AppShadows.tealGlow(),
                              ),
                              child: const Icon(
                                Icons.location_on_rounded,
                                size: 15,
                                color: AppColors.pureWhite,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Bottom-right Landmark Chip
                  Positioned(
                    right: 12,
                    bottom: 12,
                    left: 12,
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.navyPrimary.withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.directions_walk_rounded,
                              size: 13,
                              color: AppColors.tealContainer,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                office.landmark,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.pureWhite,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Actions Footer
            Padding(
              padding: EdgeInsets.all(compact ? 12 : 16),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onGetDirections,
                      style: FilledButton.styleFrom(
                        backgroundColor: isDark
                            ? AppColors.tealBright
                            : AppColors.tealPrimary,
                        foregroundColor: isDark
                            ? AppColors.navyDeep
                            : AppColors.pureWhite,
                        minimumSize: Size(0, compact ? 44 : 48),
                      ),
                      icon: const Icon(Icons.directions_rounded, size: 19),
                      label: Text(context.l10n.getDirections),
                    ),
                  ),
                  if (onCopyAddress != null) ...[
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: onCopyAddress,
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size(0, compact ? 44 : 48),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 17),
                      label: Text(
                        context.l10n.copy,
                        style: textTheme.labelLarge?.copyWith(
                          color: isDark
                              ? AppColors.tealBright
                              : AppColors.navyPrimary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StylizedMapPainter extends CustomPainter {
  const _StylizedMapPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = isDark ? const Color(0xFF10243E) : const Color(0xFFEAF2FA);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Subtle park / civic zone blocks
    final parkPaint = Paint()
      ..color = isDark
          ? const Color(0xFF12373E)
          : const Color(0xFFD5F0EC);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.06, size.height * 0.14, size.width * 0.28, size.height * 0.42),
        const Radius.circular(14),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.68, size.height * 0.48, size.width * 0.26, size.height * 0.36),
        const Radius.circular(14),
      ),
      parkPaint,
    );

    // Water/civic strip curve
    final riverPaint = Paint()
      ..color = isDark
          ? const Color(0xFF143554)
          : const Color(0xFFD3E6F7)
      ..strokeWidth = 18
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final riverPath = Path()
      ..moveTo(-10, size.height * 0.88)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.72,
        size.width + 12,
        size.height * 0.20,
      );
    canvas.drawPath(riverPath, riverPaint);

    // Minor street grid
    final gridPaint = Paint()
      ..color = isDark
          ? const Color(0xFF1C385C)
          : AppColors.pureWhite.withValues(alpha: 0.82)
      ..strokeWidth = 4;
    for (final ratio in [0.22, 0.46, 0.72]) {
      canvas.drawLine(
        Offset(0, size.height * ratio),
        Offset(size.width, size.height * ratio),
        gridPaint,
      );
    }
    for (final ratio in [0.18, 0.40, 0.64, 0.84]) {
      canvas.drawLine(
        Offset(size.width * ratio, 0),
        Offset(size.width * ratio, size.height),
        gridPaint,
      );
    }

    // Major avenue + dashed route line to pin
    final roadPaint = Paint()
      ..color = isDark ? const Color(0xFF284B78) : AppColors.pureWhite
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(0, size.height * 0.60),
      Offset(size.width, size.height * 0.34),
      roadPaint,
    );

    final routePaint = Paint()
      ..color = isDark ? AppColors.tealBright : AppColors.tealPrimary
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final routePath = Path()
      ..moveTo(size.width * 0.14, size.height * 0.74)
      ..lineTo(size.width * 0.34, size.height * 0.56)
      ..lineTo(size.width * 0.50, size.height * 0.50);
    canvas.drawPath(routePath, routePaint);

    // Starting dot
    canvas.drawCircle(
      Offset(size.width * 0.14, size.height * 0.74),
      5.5,
      Paint()..color = isDark ? AppColors.tealBright : AppColors.navyPrimary,
    );
    canvas.drawCircle(
      Offset(size.width * 0.14, size.height * 0.74),
      2.5,
      Paint()..color = AppColors.pureWhite,
    );
  }

  @override
  bool shouldRepaint(covariant _StylizedMapPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
