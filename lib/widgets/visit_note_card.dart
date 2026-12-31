import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../models/visit_note.dart';
import 'status_badge.dart';

class VisitNoteCard extends StatelessWidget {
  const VisitNoteCard({
    super.key,
    required this.note,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final VisitNote note;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  Color _accentForStatus(VisitStatus status, bool isDark) {
    switch (status) {
      case VisitStatus.completed:
        return isDark ? AppColors.tealBright : AppColors.tealPrimary;
      case VisitStatus.followUp:
        return isDark ? const Color(0xFFF59E0B) : AppColors.warning;
      case VisitStatus.pending:
        return isDark ? const Color(0xFF60A5FA) : AppColors.navyPrimary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accent = _accentForStatus(note.status, isDark);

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
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: AppSpacing.cardPaddingLg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CategoryPill(label: note.category),
                      const Spacer(),
                      StatusBadge(status: note.status),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 4,
                        height: 38,
                        margin: const EdgeInsets.only(top: 2, right: 12),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              note.title,
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              note.clientName,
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
                      const SizedBox(width: AppSpacing.xs),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    note.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                  if (note.actionItems.isNotEmpty ||
                      note.additionalNotes.trim().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (note.actionItems.isNotEmpty)
                          _MetaChip(
                            icon: Icons.description_outlined,
                            label:
                                '${note.actionItems.length} ${note.actionItems.length == 1 ? 'doc' : 'docs'}',
                          ),
                        if (note.additionalNotes.trim().isNotEmpty)
                          const _MetaChip(
                            icon: Icons.sticky_note_2_outlined,
                            label: 'Notes',
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 13.5,
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.navyPrimary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        note.formattedDate,
                        style: textTheme.labelSmall?.copyWith(
                          color: isDark
                              ? AppColors.pureWhite
                              : AppColors.navyPrimary,
                          letterSpacing: 0.1,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.tealPrimary,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          note.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (onEdit != null)
                        IconButton(
                          tooltip: 'Edit visit note',
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          onPressed: onEdit,
                          icon: Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: isDark
                                ? AppColors.tealBright
                                : AppColors.tealDark,
                          ),
                        ),
                      if (onDelete != null)
                        IconButton(
                          tooltip: 'Delete visit note',
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          onPressed: onDelete,
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: AppColors.error,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceHigh : AppColors.offWhiteCanvas,
        borderRadius: BorderRadius.circular(AppRadii.xs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
