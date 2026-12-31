import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../models/visit_appointment.dart';
import '../../routes/app_routes.dart';
import '../../services/appointments_service.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/status_badge.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({
    super.key,
    required this.appointmentsService,
    required this.onNewAppointment,
  });

  final AppointmentsService appointmentsService;
  final VoidCallback onNewAppointment;

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  bool _showCompleted = false;

  void _editAppointment(VisitAppointment appointment) {
    Navigator.of(context).pushNamed(
      AppRoutes.appointmentForm,
      arguments: appointment,
    );
  }

  void _confirmDelete(VisitAppointment appointment) {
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
        title: const Text('Delete appointment?'),
        content: Text(
          'Remove "${appointment.title}" from your visit schedule?',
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
              widget.appointmentsService.deleteAppointment(appointment.id);
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Appointment deleted.')),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showRemindersSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
        final colorScheme = Theme.of(sheetContext).colorScheme;
        final textTheme = Theme.of(sheetContext).textTheme;

        return ListenableBuilder(
          listenable: widget.appointmentsService,
          builder: (context, _) {
            final reminders = widget.appointmentsService.activeReminders;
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
                      Text('Scheduled Reminders', style: textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(
                        'Upcoming in-app visit notifications',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (reminders.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurfaceHigh
                                : AppColors.offWhiteCanvas,
                            borderRadius: BorderRadius.circular(AppRadii.md),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.notifications_off_rounded,
                                size: 30,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'No active reminders',
                                style: textTheme.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Enable a notification alert on any upcoming visit.',
                                textAlign: TextAlign.center,
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        )
                      else
                        for (final item in reminders) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurfaceHigh
                                  : AppColors.tealSoft,
                              borderRadius: BorderRadius.circular(AppRadii.md),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.notifications_active_rounded,
                                  size: 20,
                                  color: isDark
                                      ? AppColors.tealBright
                                      : AppColors.tealDark,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.titleSmall,
                                      ),
                                      Text(
                                        '${item.formattedDate} • ${item.formattedTime} (${item.reminderOption.label})',
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Turn off alert',
                                  onPressed: () => widget.appointmentsService
                                      .toggleReminder(item.id),
                                  icon: Icon(
                                    Icons.notifications_off_outlined,
                                    size: 19,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.visitScheduleTitle),
        actions: [
          ListenableBuilder(
            listenable: widget.appointmentsService,
            builder: (context, _) {
              final alertCount =
                  widget.appointmentsService.activeRemindersCount;
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: IconButton(
                  tooltip: 'Scheduled reminders',
                  onPressed: _showRemindersSheet,
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceHigh
                              : AppColors.tealSoft,
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                        child: Icon(
                          alertCount > 0
                              ? Icons.notifications_active_rounded
                              : Icons.notifications_outlined,
                          size: 20,
                          color: isDark
                              ? AppColors.tealBright
                              : AppColors.tealDark,
                        ),
                      ),
                      if (alertCount > 0)
                        Positioned(
                          right: -4,
                          top: -4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: const BoxDecoration(
                              color: AppColors.navyPrimary,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '$alertCount',
                              style: const TextStyle(
                                color: AppColors.pureWhite,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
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
      body: ListenableBuilder(
        listenable: widget.appointmentsService,
        builder: (context, _) {
          final upcoming = widget.appointmentsService.upcomingAppointments;
          final completed = widget.appointmentsService.completedAppointments;
          final alerts = widget.appointmentsService.activeRemindersCount;
          final visibleItems = _showCompleted ? completed : upcoming;

          return ListView(
            padding: AppSpacing.screenPadding,
            children: [
              // Navy-to-Teal Schedule Hero Banner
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
                      padding: AppSpacing.cardPaddingLg,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: AppColors.pureWhite
                                      .withValues(alpha: 0.16),
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.md),
                                ),
                                child: const Icon(
                                  Icons.event_note_rounded,
                                  color: AppColors.pureWhite,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.l10n.manageOfficeVisits,
                                      style: const TextStyle(
                                        color: AppColors.pureWhite,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      context.l10n.scheduleBannerSub,
                                      style: TextStyle(
                                        color: AppColors.pureWhite
                                            .withValues(alpha: 0.84),
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              _BannerStat(
                                value: '${upcoming.length}',
                                label: context.l10n.upcoming,
                              ),
                              const SizedBox(width: 10),
                              _BannerStat(
                                value: '${completed.length}',
                                label: context.l10n.completed,
                              ),
                              const SizedBox(width: 10),
                              _BannerStat(
                                value: '$alerts',
                                label: context.l10n.alerts,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Upcoming / Completed Segmented Switcher
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(
                    color:
                        isDark ? AppColors.darkBorder : AppColors.borderLight,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _SegmentButton(
                        label: '${context.l10n.upcoming} (${upcoming.length})',
                        selected: !_showCompleted,
                        onTap: () => setState(() => _showCompleted = false),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _SegmentButton(
                        label:
                            '${context.l10n.completed} (${completed.length})',
                        selected: _showCompleted,
                        onTap: () => setState(() => _showCompleted = true),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              if (visibleItems.isEmpty)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    border: Border.all(
                      color:
                          isDark ? AppColors.darkBorder : AppColors.borderLight,
                    ),
                  ),
                  child: EmptyStateView(
                    icon: _showCompleted
                        ? Icons.task_alt_rounded
                        : Icons.event_available_rounded,
                    title: _showCompleted
                        ? context.l10n.noCompletedVisits
                        : context.l10n.noUpcomingAppointments,
                    message: _showCompleted
                        ? 'Mark an upcoming visit as completed to view it here.'
                        : 'Schedule your next government office visit with a reminder.',
                    actionLabel:
                        _showCompleted ? null : context.l10n.scheduleVisitTitle,
                    onAction: _showCompleted ? null : widget.onNewAppointment,
                  ),
                )
              else
                for (int i = 0; i < visibleItems.length; i++) ...[
                  _AppointmentCard(
                    appointment: visibleItems[i],
                    onEdit: () => _editAppointment(visibleItems[i]),
                    onDelete: () => _confirmDelete(visibleItems[i]),
                    onToggleComplete: () {
                      final wasCompleted = visibleItems[i].isCompleted;
                      widget.appointmentsService
                          .toggleCompleted(visibleItems[i].id);
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              wasCompleted
                                  ? 'Moved back to Upcoming visits.'
                                  : 'Marked visit as Completed.',
                            ),
                          ),
                        );
                    },
                    onToggleReminder: () {
                      widget.appointmentsService
                          .toggleReminder(visibleItems[i].id);
                      final nowOn = !visibleItems[i].reminderEnabled;
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              nowOn
                                  ? 'Reminder enabled (${visibleItems[i].reminderOption.label}).'
                                  : 'Reminder turned off.',
                            ),
                          ),
                        );
                    },
                  ),
                  if (i != visibleItems.length - 1) const SizedBox(height: 12),
                ],
              const SizedBox(height: AppSpacing.md),
              if (visibleItems.isNotEmpty)
                Text(
                  'Tap any card bell to toggle alerts, or use Edit to change date, time & reminder.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _BannerStat extends StatelessWidget {
  const _BannerStat({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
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
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: AppColors.pureWhite.withValues(alpha: 0.82),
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

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = selected
        ? (isDark ? AppColors.tealBright : AppColors.navyPrimary)
        : Colors.transparent;
    final fgColor = selected
        ? (isDark ? AppColors.navyDeep : AppColors.pureWhite)
        : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary);

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(AppRadii.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: fgColor,
              fontSize: 13.5,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({
    required this.appointment,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleComplete,
    required this.onToggleReminder,
  });

  final VisitAppointment appointment;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleComplete;
  final VoidCallback onToggleReminder;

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
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Calendar Date Tile
                Container(
                  width: 58,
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
                        color: appointment.isCompleted
                            ? AppColors.tealPrimary
                            : (isDark
                                ? AppColors.tealBright
                                : AppColors.navyPrimary),
                        child: Text(
                          appointment.monthAbbrev,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: appointment.isCompleted
                                ? AppColors.pureWhite
                                : (isDark
                                    ? AppColors.navyDeep
                                    : AppColors.pureWhite),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Text(
                          '${appointment.dateTime.day}',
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
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          CategoryPill(label: appointment.category),
                          if (appointment.isCompleted)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.tealBright
                                        .withValues(alpha: 0.18)
                                    : AppColors.tealSoft,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.pill),
                              ),
                              child: Text(
                                'Completed',
                                style: TextStyle(
                                  color: isDark
                                      ? AppColors.tealBright
                                      : AppColors.tealDark,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        appointment.title,
                        style: textTheme.titleMedium?.copyWith(
                          decoration: appointment.isCompleted
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        appointment.officeName,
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
              ],
            ),
            const SizedBox(height: 10),
            Text(
              appointment.purpose,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _MetaPill(
                  icon: Icons.access_time_rounded,
                  label: appointment.formattedTime,
                ),
                _MetaPill(
                  icon: Icons.location_on_rounded,
                  label: appointment.location,
                ),
                if (!appointment.isCompleted)
                  InkWell(
                    onTap: onToggleReminder,
                    borderRadius: BorderRadius.circular(AppRadii.xs),
                    child: _MetaPill(
                      icon: appointment.reminderEnabled
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_off_outlined,
                      label: appointment.reminderSummary,
                      highlighted: appointment.reminderEnabled,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 6),
            Row(
              children: [
                TextButton.icon(
                  onPressed: onToggleComplete,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 36),
                  ),
                  icon: Icon(
                    appointment.isCompleted
                        ? Icons.replay_rounded
                        : Icons.check_circle_outline_rounded,
                    size: 18,
                  ),
                  label: Text(
                    appointment.isCompleted
                        ? context.l10n.reopen
                        : context.l10n.complete,
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Edit appointment',
                  visualDensity: VisualDensity.compact,
                  onPressed: onEdit,
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 19,
                    color:
                        isDark ? AppColors.tealBright : AppColors.tealDark,
                  ),
                ),
                IconButton(
                  tooltip: 'Delete appointment',
                  visualDensity: VisualDensity.compact,
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 19,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final bgColor = highlighted
        ? (isDark
            ? AppColors.tealBright.withValues(alpha: 0.18)
            : AppColors.tealSoft)
        : (isDark ? AppColors.darkSurfaceHigh : AppColors.offWhiteCanvas);
    final fgColor = highlighted
        ? (isDark ? AppColors.tealBright : AppColors.tealDark)
        : colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadii.xs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fgColor),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fgColor,
                fontSize: 11,
                fontWeight: highlighted ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
