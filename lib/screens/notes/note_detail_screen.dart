import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../models/visit_note.dart';
import '../../routes/app_routes.dart';
import '../../services/visit_notes_service.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/status_badge.dart';

class NoteDetailScreen extends StatelessWidget {
  const NoteDetailScreen({
    super.key,
    required this.noteId,
    required this.notesService,
  });

  final String noteId;
  final VisitNotesService notesService;

  void _editNote(BuildContext context, VisitNote note) {
    Navigator.of(context).pushNamed(
      AppRoutes.editNote,
      arguments: note,
    );
  }

  void _confirmDelete(BuildContext context, VisitNote note) {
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
            Icons.delete_outline_rounded,
            color: AppColors.error,
          ),
        ),
        title: const Text('Delete visit note?'),
        content: Text(
          'Remove "${note.title}" from your visit notes? This cannot be undone.',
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
              notesService.deleteNote(note.id);
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Visit note deleted.')),
              );
            },
            child: const Text('Delete'),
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

    return ListenableBuilder(
      listenable: notesService,
      builder: (context, _) {
        final note = notesService.getById(noteId);

        if (note == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Visit Details')),
            body: const EmptyStateView(
              icon: Icons.description_outlined,
              title: 'Note not found',
              message: 'This visit note may have been deleted.',
            ),
          );
        }

        final isCompleted = note.status == VisitStatus.completed;

        return Scaffold(
          appBar: AppBar(
            title: Text(context.l10n.visitDetailsTitle),
            actions: [
              IconButton(
                tooltip: 'Edit note',
                onPressed: () => _editNote(context, note),
                icon: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color:
                        isDark ? AppColors.darkSurfaceHigh : AppColors.tealSoft,
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  ),
                  child: Icon(
                    Icons.edit_rounded,
                    size: 18,
                    color: isDark ? AppColors.tealBright : AppColors.tealDark,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: IconButton(
                  tooltip: 'Delete note',
                  onPressed: () => _confirmDelete(context, note),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xl,
            ),
            children: [
              // Navy-to-Teal Header Card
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
                      right: -28,
                      top: -28,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.tealBright.withValues(alpha: 0.16),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              CategoryPill(label: note.category, onDark: true),
                              StatusBadge(status: note.status),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            note.title,
                            style: const TextStyle(
                              color: AppColors.pureWhite,
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            note.clientName,
                            style: TextStyle(
                              color: AppColors.tealContainer
                                  .withValues(alpha: 0.95),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              // Office Metadata Card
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
                      _MetaTile(
                        icon: Icons.calendar_today_rounded,
                        label: context.l10n.officeVisitDate,
                        value: note.formattedDate,
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(),
                      ),
                      _MetaTile(
                        icon: Icons.account_balance_rounded,
                        label: context.l10n.deptOfficeLabel,
                        value: note.clientName,
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(),
                      ),
                      _MetaTile(
                        icon: Icons.location_on_rounded,
                        label: context.l10n.officeCounterLabel,
                        value: note.location,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              // Purpose of Visit Card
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.assignment_rounded,
                            size: 20,
                            color: isDark
                                ? AppColors.tealBright
                                : AppColors.tealPrimary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            context.l10n.purposeOfVisit,
                            style: textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        note.summary,
                        style: textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (note.actionItems.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.borderLight,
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
                            Icon(
                              Icons.checklist_rounded,
                              size: 20,
                              color: isDark
                                  ? AppColors.tealBright
                                  : AppColors.tealPrimary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              context.l10n.requiredDocuments,
                              style: textTheme.titleMedium,
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkSurfaceHigh
                                    : AppColors.tealSoft,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.pill),
                              ),
                              child: Text(
                                '${note.actionItems.length}',
                                style: textTheme.labelSmall?.copyWith(
                                  color: isDark
                                      ? AppColors.tealBright
                                      : AppColors.tealDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        for (int i = 0; i < note.actionItems.length; i++) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurfaceHigh
                                  : AppColors.offWhiteCanvas,
                              borderRadius: BorderRadius.circular(AppRadii.sm),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  isCompleted
                                      ? Icons.check_circle_rounded
                                      : Icons.description_outlined,
                                  size: 19,
                                  color: isDark
                                      ? AppColors.tealBright
                                      : AppColors.tealPrimary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    note.actionItems[i],
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (i != note.actionItems.length - 1)
                            const SizedBox(height: 8),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              if (note.additionalNotes.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.borderLight,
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
                            Icon(
                              Icons.sticky_note_2_rounded,
                              size: 20,
                              color: isDark
                                  ? AppColors.tealBright
                                  : AppColors.tealPrimary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              context.l10n.additionalNotes,
                              style: textTheme.titleMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurfaceHigh
                                : AppColors.offWhiteCanvas,
                            borderRadius: BorderRadius.circular(AppRadii.md),
                          ),
                          child: Text(
                            note.additionalNotes,
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              height: 1.55,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: isCompleted
                      ? AppColors.navyPrimary
                      : (isDark ? AppColors.tealBright : AppColors.tealPrimary),
                  foregroundColor: isCompleted
                      ? AppColors.pureWhite
                      : (isDark ? AppColors.navyDeep : AppColors.pureWhite),
                ),
                onPressed: () {
                  final nextStatus = isCompleted
                      ? VisitStatus.pending
                      : VisitStatus.completed;
                  notesService.updateStatus(note.id, nextStatus);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isCompleted
                            ? 'Marked as Pending.'
                            : 'Marked as Completed.',
                      ),
                    ),
                  );
                },
                icon: Icon(
                  isCompleted
                      ? Icons.replay_rounded
                      : Icons.check_circle_rounded,
                ),
                label: Text(
                  isCompleted
                      ? context.l10n.reopenVisitNote
                      : context.l10n.markAsCompleted,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _editNote(context, note),
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      label: Text(context.l10n.editNote),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: BorderSide(
                          color: AppColors.error.withValues(alpha: 0.35),
                        ),
                      ),
                      onPressed: () => _confirmDelete(context, note),
                      icon:
                          const Icon(Icons.delete_outline_rounded, size: 19),
                      label: Text(context.l10n.delete),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetaTile extends StatelessWidget {
  const _MetaTile({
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
            color: isDark ? AppColors.darkSurfaceHigh : AppColors.tealSoft,
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
          child: Icon(
            icon,
            size: 19,
            color: isDark ? AppColors.tealBright : AppColors.tealDark,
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
