import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../models/app_notification.dart';
import '../../routes/app_routes.dart';
import '../../services/notifications_service.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/section_header.dart';

enum _NotificationFilter {
  all('All'),
  unread('Unread'),
  read('Read'),
  reminders('Reminders'),
  updates('Updates');

  const _NotificationFilter(this.label);
  final String label;
}

class NotificationCentreScreen extends StatefulWidget {
  const NotificationCentreScreen({
    super.key,
    required this.notificationsService,
    this.onOpenSchedule,
  });

  final NotificationsService notificationsService;
  final VoidCallback? onOpenSchedule;

  @override
  State<NotificationCentreScreen> createState() =>
      _NotificationCentreScreenState();
}

class _NotificationCentreScreenState extends State<NotificationCentreScreen> {
  _NotificationFilter _filter = _NotificationFilter.all;

  List<AppNotification> _applyFilter(List<AppNotification> items) {
    switch (_filter) {
      case _NotificationFilter.all:
        return items;
      case _NotificationFilter.unread:
        return items.where((item) => !item.isRead).toList();
      case _NotificationFilter.read:
        return items.where((item) => item.isRead).toList();
      case _NotificationFilter.reminders:
        return items
            .where((item) => item.type == NotificationType.reminder)
            .toList();
      case _NotificationFilter.updates:
        return items
            .where((item) => item.type == NotificationType.update)
            .toList();
    }
  }

  void _confirmClearAll() {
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
            Icons.notifications_off_rounded,
            color: AppColors.error,
          ),
        ),
        title: const Text('Clear all notifications?'),
        content: const Text(
          'This removes all reminders and updates from your notification history.',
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
              widget.notificationsService.clearAll();
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All notifications cleared.')),
              );
            },
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  void _deleteWithUndo(AppNotification item) {
    final removed = widget.notificationsService.deleteNotification(item.id);
    if (removed == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${removed.title}".'),
          action: SnackBarAction(
            label: 'Undo',
            textColor: AppColors.tealBright,
            onPressed: () =>
                widget.notificationsService.restoreNotification(removed),
          ),
        ),
      );
  }

  void _handleAction(AppNotification item) {
    widget.notificationsService.markAsRead(item.id);
    if (item.actionLabel == 'View Offices') {
      Navigator.of(context).pushNamed(AppRoutes.officesDirectory);
    } else if (item.actionLabel == 'View Schedule') {
      if (widget.onOpenSchedule != null) {
        Navigator.of(context).pop();
        widget.onOpenSchedule!();
      } else {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.notificationCentreTitle),
        actions: [
          ListenableBuilder(
            listenable: widget.notificationsService,
            builder: (context, _) {
              final hasUnread = widget.notificationsService.unreadCount > 0;
              final hasAny = widget.notificationsService.totalCount > 0;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasUnread)
                    IconButton(
                      tooltip: 'Mark all read',
                      onPressed: () {
                        widget.notificationsService.markAllRead();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('All notifications marked as read.'),
                          ),
                        );
                      },
                      icon: Icon(
                        Icons.done_all_rounded,
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.tealDark,
                      ),
                    ),
                  if (hasAny)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: TextButton(
                        onPressed: _confirmClearAll,
                        child: Text(context.l10n.clearAll),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.notificationsService,
        builder: (context, _) {
          final allItems = widget.notificationsService.items;
          final filtered = _applyFilter(allItems);
          final unreadCount = widget.notificationsService.unreadCount;
          final readCount = widget.notificationsService.readCount;
          final totalCount = widget.notificationsService.totalCount;

          // Group filtered history in chronological bucket order
          final groups = <String, List<AppNotification>>{};
          for (final label in const ['Today', 'Yesterday', 'Earlier']) {
            final matching =
                filtered.where((item) => item.historyGroup == label).toList();
            if (matching.isNotEmpty) {
              groups[label] = matching;
            }
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xl,
            ),
            children: [
              // Navy-to-Teal Notification Summary Banner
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
                        width: 128,
                        height: 128,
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
                                  Icons.notifications_active_rounded,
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
                                      unreadCount > 0
                                          ? context.l10n
                                              .unreadAlerts(unreadCount)
                                          : context.l10n.allCaughtUp,
                                      style: const TextStyle(
                                        color: AppColors.pureWhite,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      context.l10n.notificationBannerSub,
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
                              _BannerMetric(
                                value: '$unreadCount',
                                label: context.l10n.unread,
                              ),
                              const SizedBox(width: 10),
                              _BannerMetric(
                                value: '$readCount',
                                label: context.l10n.read,
                              ),
                              const SizedBox(width: 10),
                              _BannerMetric(
                                value: '$totalCount',
                                label: context.l10n.history,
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

              // Filter Chips
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final option in _NotificationFilter.values) ...[
                      FilterChip(
                        label: Text(
                          option == _NotificationFilter.unread
                              ? '${context.l10n.unread} ($unreadCount)'
                              : option == _NotificationFilter.read
                                  ? '${context.l10n.read} ($readCount)'
                                  : option == _NotificationFilter.all
                                      ? context.l10n.all
                                      : option == _NotificationFilter.reminders
                                          ? context.l10n.reminders
                                          : context.l10n.updates,
                        ),
                        selected: _filter == option,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _filter = option),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              if (totalCount == 0)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    border: Border.all(
                      color:
                          isDark ? AppColors.darkBorder : AppColors.borderLight,
                    ),
                  ),
                  child: EmptyStateView(
                    icon: Icons.notifications_none_rounded,
                    title: context.l10n.noNotificationsYet,
                    message:
                        'Your notification history is empty. Reminders and updates will appear here.',
                    actionLabel: context.l10n.restoreSampleAlerts,
                    onAction: () =>
                        widget.notificationsService.restoreDefaults(),
                  ),
                )
              else if (filtered.isEmpty)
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
                    icon: Icons.filter_list_off_rounded,
                    title: 'No ${_filter.label.toLowerCase()} notifications',
                    message:
                        'Switch back to All to view your full notification history.',
                    actionLabel: 'Show All',
                    onAction: () =>
                        setState(() => _filter = _NotificationFilter.all),
                  ),
                )
              else
                for (final entry in groups.entries) ...[
                  SectionHeader(
                    title: context.l10n.historyBucketLabel(entry.key),
                    subtitle:
                        '${entry.value.length} ${entry.value.length == 1 ? 'notification' : 'notifications'}',
                  ),
                  const SizedBox(height: AppSpacing.sm + 2),
                  for (int i = 0; i < entry.value.length; i++) ...[
                    _NotificationCard(
                      item: entry.value[i],
                      onTap: () => widget.notificationsService
                          .markAsRead(entry.value[i].id),
                      onToggleRead: () => widget.notificationsService
                          .toggleRead(entry.value[i].id),
                      onDelete: () => _deleteWithUndo(entry.value[i]),
                      onAction: entry.value[i].actionLabel == null
                          ? null
                          : () => _handleAction(entry.value[i]),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _BannerMetric extends StatelessWidget {
  const _BannerMetric({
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

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.onTap,
    required this.onToggleRead,
    required this.onDelete,
    this.onAction,
  });

  final AppNotification item;
  final VoidCallback onTap;
  final VoidCallback onToggleRead;
  final VoidCallback onDelete;
  final VoidCallback? onAction;

  IconData _iconForType(NotificationType type) {
    switch (type) {
      case NotificationType.reminder:
        return Icons.alarm_rounded;
      case NotificationType.update:
        return Icons.campaign_rounded;
      case NotificationType.checklist:
        return Icons.fact_check_rounded;
      case NotificationType.system:
        return Icons.auto_awesome_rounded;
    }
  }

  Color _accentForType(NotificationType type, bool isDark) {
    switch (type) {
      case NotificationType.reminder:
        return isDark ? AppColors.tealBright : AppColors.tealPrimary;
      case NotificationType.update:
        return isDark ? const Color(0xFF93C5FD) : AppColors.navyPrimary;
      case NotificationType.checklist:
        return isDark ? const Color(0xFFFCD34D) : AppColors.warning;
      case NotificationType.system:
        return isDark ? AppColors.tealBright : AppColors.tealDark;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accent = _accentForType(item.type, isDark);
    final isUnread = !item.isRead;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isUnread
            ? (isDark
                ? AppColors.darkSurfaceHigh
                : const Color(0xFFF0FAF9))
            : colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(
          color: isUnread
              ? AppColors.tealPrimary.withValues(alpha: 0.45)
              : (isDark ? AppColors.darkBorder : AppColors.borderLight),
          width: isUnread ? 1.3 : 1,
        ),
        boxShadow: isUnread ? AppShadows.softCard(isDark: isDark) : const [],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: isDark ? 0.18 : 0.12),
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                        child: Icon(
                          _iconForType(item.type),
                          size: 22,
                          color: accent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (isUnread) ...[
                                  Container(
                                    width: 8,
                                    height: 8,
                                    margin: const EdgeInsets.only(right: 6),
                                    decoration: const BoxDecoration(
                                      color: AppColors.tealPrimary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: isUnread
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent.withValues(
                                      alpha: isDark ? 0.18 : 0.10,
                                    ),
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.pill),
                                  ),
                                  child: Text(
                                    context.l10n.notificationTypeLabel(
                                      item.type.name,
                                    ),
                                    style: TextStyle(
                                      color: accent,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  item.formattedTimeAgo,
                                  style: textTheme.bodySmall?.copyWith(
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.message,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Divider(),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (onAction != null && item.actionLabel != null)
                        TextButton.icon(
                          onPressed: onAction,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            minimumSize: const Size(0, 34),
                          ),
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                          ),
                          label: Text(item.actionLabel!),
                        )
                      else
                        Text(
                          isUnread ? context.l10n.unread : context.l10n.read,
                          style: textTheme.labelSmall?.copyWith(
                            color: isUnread
                                ? (isDark
                                    ? AppColors.tealBright
                                    : AppColors.tealDark)
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: onToggleRead,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 34),
                        ),
                        icon: Icon(
                          isUnread
                              ? Icons.mark_email_read_rounded
                              : Icons.mark_email_unread_rounded,
                          size: 17,
                        ),
                        label: Text(
                          isUnread
                              ? context.l10n.markRead
                              : context.l10n.markUnread,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Delete notification',
                        visualDensity: VisualDensity.compact,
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
