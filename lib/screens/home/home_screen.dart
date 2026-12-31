import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../routes/app_routes.dart';
import '../../services/visit_notes_service.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/stat_summary_card.dart';
import '../../widgets/visit_note_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.notesService,
    required this.onNewNote,
    required this.onViewAllNotes,
  });

  final VisitNotesService notesService;
  final VoidCallback onNewNote;
  final VoidCallback onViewAllNotes;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.description_outlined,
                color: AppColors.pureWhite,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.sm + 2),
            const Text(AppConstants.appName),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: notesService,
        builder: (context, _) {
          final recentNotes = notesService.recentNotes;

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              96,
            ),
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primaryBlue,
                      AppColors.accentBlue,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.pureWhite.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: const Text(
                        'FIELD & CLIENT LOG',
                        style: TextStyle(
                          color: AppColors.pureWhite,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'Keep every visit clear\nand actionable.',
                      style: TextStyle(
                        color: AppColors.pureWhite,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      AppConstants.appTagline,
                      style: TextStyle(
                        color: AppColors.pureWhite.withValues(alpha: 0.9),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton.icon(
                      onPressed: onNewNote,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.pureWhite,
                        foregroundColor: AppColors.primaryBlue,
                      ),
                      icon: const Icon(Icons.edit_note),
                      label: const Text('Create Visit Note'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Overview',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              Row(
                children: [
                  Expanded(
                    child: StatSummaryCard(
                      label: 'Total Visits',
                      value: '${notesService.totalCount}',
                      icon: Icons.folder_copy_outlined,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm + 4),
                  Expanded(
                    child: StatSummaryCard(
                      label: 'Follow-ups',
                      value: '${notesService.followUpCount}',
                      icon: Icons.flag_outlined,
                      accentColor: AppColors.warning,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              Row(
                children: [
                  Expanded(
                    child: StatSummaryCard(
                      label: 'Pending',
                      value: '${notesService.pendingCount}',
                      icon: Icons.schedule_outlined,
                      accentColor: AppColors.accentBlue,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm + 4),
                  Expanded(
                    child: StatSummaryCard(
                      label: 'Completed',
                      value: '${notesService.completedCount}',
                      icon: Icons.check_circle_outline,
                      accentColor: AppColors.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Text(
                    'Recent Visit Notes',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: onViewAllNotes,
                    child: const Text('View all'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (recentNotes.isEmpty)
                EmptyStateView(
                  icon: Icons.note_add_outlined,
                  title: 'No visit notes yet',
                  message: 'Create your first visit note to start tracking updates.',
                  actionLabel: 'New Note',
                  onAction: onNewNote,
                )
              else
                for (final note in recentNotes) ...[
                  VisitNoteCard(
                    note: note,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.noteDetail,
                      arguments: note,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm + 4),
                ],
            ],
          );
        },
      ),
    );
  }
}
