import 'package:material_ui/material_ui.dart';

import '../core/localization/app_localizations.dart';
import '../core/theme/app_colors.dart';
import '../models/visit_note.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final VisitStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = _StatusPalette.fromStatus(status, isDark: isDark);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: palette.foreground,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            context.l10n.statusLabel(status.name),
            style: TextStyle(
              color: palette.foreground,
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.15,
            ),
          ),
        ],
      ),
    );
  }
}

class CategoryPill extends StatelessWidget {
  const CategoryPill({
    super.key,
    required this.label,
    this.onDark = false,
  });

  final String label;
  final bool onDark;

  static IconData iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'aadhaar':
        return Icons.fingerprint_rounded;
      case 'pan':
        return Icons.credit_card_rounded;
      case 'certificates':
        return Icons.workspace_premium_rounded;
      case 'ration card':
        return Icons.local_grocery_store_rounded;
      case 'passport':
        return Icons.flight_takeoff_rounded;
      case 'education':
        return Icons.school_rounded;
      case 'employment':
        return Icons.work_rounded;
      case 'welfare schemes':
        return Icons.volunteer_activism_rounded;
      case 'inspection':
        return Icons.fact_check_rounded;
      case 'client visit':
        return Icons.handshake_rounded;
      case 'maintenance':
        return Icons.build_circle_rounded;
      case 'review':
        return Icons.analytics_rounded;
      case 'follow-up':
        return Icons.flag_rounded;
      default:
        return Icons.description_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = onDark
        ? AppColors.pureWhite.withValues(alpha: 0.16)
        : isDark
            ? AppColors.darkSurfaceHigh
            : AppColors.navySoft;
    final fg = onDark
        ? AppColors.pureWhite
        : isDark
            ? AppColors.tealBright
            : AppColors.navyPrimary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconForCategory(label), size: 13, color: fg),
          const SizedBox(width: 5),
          Text(
            context.l10n.categoryName(label),
            style: TextStyle(
              color: fg,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.15,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPalette {
  const _StatusPalette({
    required this.background,
    required this.foreground,
  });

  final Color background;
  final Color foreground;

  static _StatusPalette fromStatus(VisitStatus status, {required bool isDark}) {
    switch (status) {
      case VisitStatus.completed:
        return _StatusPalette(
          background: isDark
              ? AppColors.tealBright.withValues(alpha: 0.18)
              : AppColors.successContainer,
          foreground: isDark ? const Color(0xFF5EEAD4) : AppColors.success,
        );
      case VisitStatus.followUp:
        return _StatusPalette(
          background: isDark
              ? const Color(0xFFF59E0B).withValues(alpha: 0.18)
              : AppColors.warningContainer,
          foreground: isDark ? const Color(0xFFFCD34D) : AppColors.warning,
        );
      case VisitStatus.pending:
        return _StatusPalette(
          background: isDark
              ? const Color(0xFF60A5FA).withValues(alpha: 0.18)
              : AppColors.pendingContainer,
          foreground: isDark ? const Color(0xFF93C5FD) : AppColors.pending,
        );
    }
  }
}
