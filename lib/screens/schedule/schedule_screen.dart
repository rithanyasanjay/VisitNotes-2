import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../routes/app_routes.dart';
import '../../services/visit_notes_service.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/status_badge.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({
    super.key,
    required this.notesService,
    required this.onNewNote,
  });

  final VisitNotesService notesService;
  final VoidCallback onNewNote;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Upcoming Schedule'),
      ),
      body: ListenableBuilder(
        listenable: notesService,
        builder: (context, _) {
          final upcoming = notesService.upcomingVisits;

          if (upcoming.isEmpty) {
            return EmptyStateView(
              icon: Icons.event_available_rounded,
              title: 'All caught up',
              message: 'No pending or follow-up visits scheduled right now.',
              actionLabel: 'Schedule Visit',
              onAction: onNewNote,
            );
          }

          return ListView(
            padding: AppSpacing.screenPadding,
            children: [
              // Summary Banner
              Container(
                padding: AppSpacing.cardPaddingLg,
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  boxShadow: isDark ? const [] : AppShadows.heroGlow(),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppColors.pureWhite.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(AppRadii.md),
                      ),
                      child: const Icon(
                        Icons.event_note_rounded,
                        color: AppColors.pureWhite,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${upcoming.length} upcoming ${upcoming.length == 1 ? 'visit' : 'visits'}',
                            style: const TextStyle(
                              color: AppColors.pureWhite,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Pending visits and follow-ups sorted by date',
                            style: TextStyle(
                              color: AppColors.pureWhite.withValues(alpha: 0.84),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              for (int i = 0; i < upcoming.length; i++) ...[
                _ScheduleCard(
                  noteMonth: _monthLabel(upcoming[i].visitDate.month),
                  noteDay: '${upcoming[i].visitDate.day}',
                  title: upcoming[i].title,
                  clientName: upcoming[i].clientName,
                  location: upcoming[i].location,
                  statusWidget: StatusBadge(
                    status: upcoming[i].status,
                    compact: true,
                  ),
                  onTap: () => Navigator.of(context).pushNamed(
                    AppRoutes.noteDetail,
                    arguments: upcoming[i],
                  ),
                  colorScheme: colorScheme,
                  textTheme: textTheme,
                  isDark: isDark,
                ),
                if (i != upcoming.length - 1) const SizedBox(height: 12),
              ],
            ],
          );
        },
      ),
    );
  }

  String _monthLabel(int month) {
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    return months[month - 1];
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({
    required this.noteMonth,
    required this.noteDay,
    required this.title,
    required this.clientName,
    required this.location,
    required this.statusWidget,
    required this.onTap,
    required this.colorScheme,
    required this.textTheme,
    required this.isDark,
  });

  final String noteMonth;
  final String noteDay;
  final String title;
  final String clientName;
  final String location;
  final Widget statusWidget;
  final VoidCallback onTap;
  final ColorScheme colorScheme;
  final TextTheme textTheme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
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
              padding: AppSpacing.cardPadding,
              child: Row(
                children: [
                  Container(
                    width: 60,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceHigh
                          : AppColors.offWhiteCanvas,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.borderLight,
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          color: isDark
                              ? AppColors.tealBright
                              : AppColors.navyPrimary,
                          child: Text(
                            noteMonth,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.navyDeep
                                  : AppColors.pureWhite,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            noteDay,
                            style: textTheme.titleLarge?.copyWith(
                              color: isDark
                                  ? AppColors.pureWhite
                                  : AppColors.navyPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          clientName,
                          style: textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? AppColors.tealBright
                                : AppColors.tealDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              size: 14,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            statusWidget,
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: colorScheme.onSurfaceVariant,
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
