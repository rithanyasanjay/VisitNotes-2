import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../routes/app_routes.dart';
import '../../services/visit_notes_service.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_summary_card.dart';
import '../../widgets/visit_note_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.notesService,
    required this.onNewNote,
    required this.onViewAllNotes,
    required this.onViewSchedule,
  });

  final VisitNotesService notesService;
  final VoidCallback onNewNote;
  final VoidCallback onViewAllNotes;
  final VoidCallback onViewSchedule;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.navyPrimary, AppColors.tealPrimary],
                ),
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: const Icon(
                Icons.description_rounded,
                color: AppColors.pureWhite,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConstants.appName,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                Text(
                  'Public Office Log',
                  style: textTheme.labelSmall?.copyWith(
                    color: isDark
                        ? AppColors.tealBright
                        : AppColors.tealPrimary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: IconButton(
              tooltip: 'View schedule',
              onPressed: onViewSchedule,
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
                  Icons.event_note_rounded,
                  size: 20,
                  color:
                      isDark ? AppColors.tealBright : AppColors.tealDark,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: notesService,
        builder: (context, _) {
          final recentNotes = notesService.recentNotes;

          return ListView(
            padding: AppSpacing.screenPadding,
            children: [
              // Premium Navy -> Teal Hero Banner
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
                      right: -36,
                      top: -36,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.tealBright.withValues(alpha: 0.16),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 28,
                      bottom: -48,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.pureWhite.withValues(alpha: 0.08),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.pureWhite.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(AppRadii.pill),
                              border: Border.all(
                                color:
                                    AppColors.pureWhite.withValues(alpha: 0.22),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 13,
                                  color: AppColors.tealContainer,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'FIELD & OFFICE WORKSPACE',
                                  style: TextStyle(
                                    color: AppColors.pureWhite,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md + 2),
                          const Text(
                            'Keep every visit clear\nand actionable.',
                            style: TextStyle(
                              color: AppColors.pureWhite,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            AppConstants.appTagline,
                            style: TextStyle(
                              color: AppColors.pureWhite.withValues(alpha: 0.86),
                              fontSize: 14,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Wrap(
                            spacing: AppSpacing.sm + 2,
                            runSpacing: AppSpacing.sm,
                            children: [
                              FilledButton.icon(
                                onPressed: onNewNote,
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.pureWhite,
                                  foregroundColor: AppColors.navyPrimary,
                                  minimumSize: const Size(0, 46),
                                ),
                                icon: const Icon(
                                  Icons.edit_note_rounded,
                                  size: 20,
                                  color: AppColors.tealDark,
                                ),
                                label: const Text('Create Visit Note'),
                              ),
                              OutlinedButton.icon(
                                onPressed: onViewAllNotes,
                                style: OutlinedButton.styleFrom(
                                  backgroundColor:
                                      AppColors.pureWhite.withValues(alpha: 0.12),
                                  foregroundColor: AppColors.pureWhite,
                                  side: BorderSide(
                                    color: AppColors.pureWhite
                                        .withValues(alpha: 0.30),
                                  ),
                                  minimumSize: const Size(0, 46),
                                ),
                                icon: const Icon(
                                  Icons.folder_open_rounded,
                                  size: 18,
                                ),
                                label: const Text('Browse'),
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
              // Quick Action Strip
              Row(
                children: [
                  Expanded(
                    child: _QuickActionTile(
                      icon: Icons.add_box_rounded,
                      label: 'New Log',
                      accent: AppColors.tealPrimary,
                      onTap: onNewNote,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm + 4),
                  Expanded(
                    child: _QuickActionTile(
                      icon: Icons.search_rounded,
                      label: 'Search Notes',
                      accent: AppColors.navyPrimary,
                      onTap: onViewAllNotes,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm + 4),
                  Expanded(
                    child: _QuickActionTile(
                      icon: Icons.calendar_today_rounded,
                      label: 'Schedule',
                      accent: AppColors.tealDark,
                      onTap: onViewSchedule,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(
                title: 'Overview',
                subtitle: 'Live snapshot of your visit records',
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              Row(
                children: [
                  Expanded(
                    child: StatSummaryCard(
                      label: 'Total Visits',
                      value: '${notesService.totalCount}',
                      icon: Icons.folder_copy_rounded,
                      accentColor:
                          isDark ? const Color(0xFF93C5FD) : AppColors.navyPrimary,
                      tintColor: isDark
                          ? AppColors.darkSurfaceHigh
                          : AppColors.navySoft,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm + 4),
                  Expanded(
                    child: StatSummaryCard(
                      label: 'Follow-ups',
                      value: '${notesService.followUpCount}',
                      icon: Icons.flag_rounded,
                      accentColor:
                          isDark ? const Color(0xFFFCD34D) : AppColors.warning,
                      tintColor: isDark
                          ? const Color(0xFFF59E0B).withValues(alpha: 0.16)
                          : AppColors.warningContainer,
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
                      icon: Icons.schedule_rounded,
                      accentColor:
                          isDark ? const Color(0xFF93C5FD) : AppColors.pending,
                      tintColor: isDark
                          ? const Color(0xFF3B82F6).withValues(alpha: 0.16)
                          : AppColors.pendingContainer,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm + 4),
                  Expanded(
                    child: StatSummaryCard(
                      label: 'Completed',
                      value: '${notesService.completedCount}',
                      icon: Icons.verified_rounded,
                      accentColor:
                          isDark ? AppColors.tealBright : AppColors.tealPrimary,
                      tintColor: isDark
                          ? AppColors.tealBright.withValues(alpha: 0.16)
                          : AppColors.tealSoft,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(
                title: 'Recent Visit Notes',
                actionLabel: 'View all',
                onAction: onViewAllNotes,
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              if (recentNotes.isEmpty)
                Container(
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    border: Border.all(
                      color:
                          isDark ? AppColors.darkBorder : AppColors.borderLight,
                    ),
                  ),
                  child: EmptyStateView(
                    icon: Icons.note_add_rounded,
                    title: 'No visit notes yet',
                    message:
                        'Create your first visit note to start tracking updates.',
                    actionLabel: 'New Note',
                    onAction: onNewNote,
                  ),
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

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final effectiveAccent = isDark ? AppColors.tealBright : accent;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.borderLight,
        ),
        boxShadow: AppShadows.softCard(isDark: isDark),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 14,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: effectiveAccent.withValues(alpha: isDark ? 0.16 : 0.10),
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    child: Icon(icon, size: 20, color: effectiveAccent),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurface,
                      letterSpacing: 0.1,
                    ),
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
