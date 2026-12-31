import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../models/government_office.dart';
import '../../routes/app_routes.dart';
import '../../services/document_checklist_service.dart';
import '../../services/favorites_service.dart';
import '../../services/government_offices_data.dart';
import '../../services/government_services_data.dart';
import '../../widgets/office_map_card.dart';
import '../../widgets/service_list_card.dart';
import '../../widgets/status_badge.dart';

Future<void> showOfficeDirectionsSheet({
  required BuildContext context,
  required GovernmentOffice office,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
      final colorScheme = Theme.of(sheetContext).colorScheme;
      final textTheme = Theme.of(sheetContext).textTheme;

      Future<void> copyText(String value, String label) async {
        await Clipboard.setData(ClipboardData(text: value));
        if (!sheetContext.mounted) return;
        ScaffoldMessenger.of(sheetContext).showSnackBar(
          SnackBar(content: Text('Copied $label')),
        );
      }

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
                      color:
                          isDark ? AppColors.darkBorder : AppColors.borderLight,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md + 4),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: AppColors.tealGradient,
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                      ),
                      child: const Icon(
                        Icons.directions_rounded,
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
                            sheetContext.l10n.mapDirectionsTitle,
                            style: textTheme.titleLarge,
                          ),
                          Text(
                            office.officeName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceHigh
                        : AppColors.tealSoft,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.directions_transit_rounded,
                        size: 20,
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.tealDark,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          office.transitHint,
                          style: textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? AppColors.pureWhite
                                : AppColors.navyPrimary,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Step-by-step Route', style: textTheme.titleSmall),
                const SizedBox(height: 10),
                for (int i = 0; i < office.directionsSteps.length; i++) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.tealBright
                              : AppColors.navyPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.navyDeep
                                  : AppColors.pureWhite,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            office.directionsSteps[i],
                            style: textTheme.bodyMedium?.copyWith(height: 1.4),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (i != office.directionsSteps.length - 1)
                    const SizedBox(height: 10),
                ],
                const SizedBox(height: AppSpacing.md + 2),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceHigh
                        : AppColors.offWhiteCanvas,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    border: Border.all(
                      color:
                          isDark ? AppColors.darkBorder : AppColors.borderLight,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.link_rounded,
                        size: 18,
                        color: AppColors.tealPrimary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          office.mapDirectionsUrl,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? AppColors.tealBright
                                : AppColors.tealDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            copyText(office.address, 'office address'),
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: Text(sheetContext.l10n.copyAddress),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => copyText(
                          office.mapDirectionsUrl,
                          'Google Maps link',
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: isDark
                              ? AppColors.tealBright
                              : AppColors.tealPrimary,
                          foregroundColor: isDark
                              ? AppColors.navyDeep
                              : AppColors.pureWhite,
                        ),
                        icon: const Icon(Icons.map_rounded, size: 18),
                        label: Text(sheetContext.l10n.copyMapLink),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class OfficeDetailScreen extends StatelessWidget {
  const OfficeDetailScreen({
    super.key,
    required this.office,
    required this.favoritesService,
    required this.checklistService,
  });

  final GovernmentOffice office;
  final FavoritesService favoritesService;
  final DocumentChecklistService checklistService;

  Future<void> _copyToClipboard(
    BuildContext context,
    String value,
    String label,
  ) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $label')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final availableServices =
        GovernmentServicesData.byCategory(office.categoryId);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.officeInfoTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: IconButton(
              tooltip: 'Directions',
              onPressed: () => showOfficeDirectionsSheet(
                context: context,
                office: office,
              ),
              icon: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color:
                      isDark ? AppColors.darkSurfaceHigh : AppColors.tealSoft,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: Icon(
                  Icons.directions_rounded,
                  size: 20,
                  color: isDark ? AppColors.tealBright : AppColors.tealDark,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          12,
          AppSpacing.md,
          12,
        ),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.borderLight,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _copyToClipboard(
                    context,
                    office.contactNumber,
                    'contact number',
                  ),
                  icon: const Icon(Icons.phone_rounded, size: 18),
                  label: Text(context.l10n.copyPhone),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => showOfficeDirectionsSheet(
                    context: context,
                    office: office,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: isDark
                        ? AppColors.tealBright
                        : AppColors.tealPrimary,
                    foregroundColor:
                        isDark ? AppColors.navyDeep : AppColors.pureWhite,
                  ),
                  icon: const Icon(Icons.directions_rounded, size: 19),
                  label: Text(context.l10n.directions),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          // Navy-to-Teal Office Hero Card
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
                    width: 132,
                    height: 132,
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
                      Row(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color:
                                  AppColors.pureWhite.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(AppRadii.md),
                              border: Border.all(
                                color:
                                    AppColors.pureWhite.withValues(alpha: 0.25),
                              ),
                            ),
                            child: Icon(
                              office.icon,
                              color: AppColors.pureWhite,
                              size: 28,
                            ),
                          ),
                          const Spacer(),
                          CategoryPill(
                            label: office.categoryLabel,
                            onDark: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        office.officeName,
                        style: const TextStyle(
                          color: AppColors.pureWhite,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        office.departmentName,
                        style: TextStyle(
                          color:
                              AppColors.tealContainer.withValues(alpha: 0.95),
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.pureWhite.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          border: Border.all(
                            color: AppColors.pureWhite.withValues(alpha: 0.20),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 14,
                              color: AppColors.tealContainer,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                office.workingHoursSummary,
                                style: const TextStyle(
                                  color: AppColors.pureWhite,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Stylized Map Directions Card
          OfficeMapCard(
            office: office,
            onGetDirections: () => showOfficeDirectionsSheet(
              context: context,
              office: office,
            ),
            onCopyAddress: () => _copyToClipboard(
              context,
              office.address,
              'office address',
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Office Address Card
          _OfficeSectionCard(
            icon: Icons.location_on_rounded,
            title: context.l10n.officeAddress,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  office.address,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),
                _InfoTileRow(
                  icon: Icons.place_rounded,
                  label: 'Landmark',
                  value: office.landmark,
                ),
                const SizedBox(height: 8),
                _InfoTileRow(
                  icon: Icons.meeting_room_rounded,
                  label: 'Desk / Counter',
                  value: office.counterNote,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Contact Information Card
          _OfficeSectionCard(
            icon: Icons.call_rounded,
            title: context.l10n.contactInfo,
            child: Column(
              children: [
                _CopyableContactRow(
                  icon: Icons.phone_rounded,
                  label: 'Office Contact Number',
                  value: office.contactNumber,
                  onCopy: () => _copyToClipboard(
                    context,
                    office.contactNumber,
                    'contact number',
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(),
                ),
                _CopyableContactRow(
                  icon: Icons.support_agent_rounded,
                  label: 'Toll-Free / Helpline',
                  value: office.helplineNumber,
                  onCopy: () => _copyToClipboard(
                    context,
                    office.helplineNumber,
                    'helpline number',
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(),
                ),
                _CopyableContactRow(
                  icon: Icons.email_rounded,
                  label: 'Official Email Desk',
                  value: office.email,
                  onCopy: () => _copyToClipboard(
                    context,
                    office.email,
                    'email address',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Working Hours Card
          _OfficeSectionCard(
            icon: Icons.access_time_filled_rounded,
            title: context.l10n.workingHours,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < office.weeklySchedule.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            office.weeklySchedule[i].days,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: office.weeklySchedule[i].isClosed
                                ? (isDark
                                    ? const Color(0xFF4C1423)
                                    : AppColors.errorContainer)
                                : (isDark
                                    ? AppColors.darkSurfaceHigh
                                    : AppColors.tealSoft),
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Text(
                            office.weeklySchedule[i].hours,
                            style: TextStyle(
                              color: office.weeklySchedule[i].isClosed
                                  ? (isDark
                                      ? const Color(0xFFFB7185)
                                      : AppColors.error)
                                  : (isDark
                                      ? AppColors.tealBright
                                      : AppColors.tealDark),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i != office.weeklySchedule.length - 1) const Divider(),
                ],
                const SizedBox(height: 10),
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
                        Icons.lightbulb_rounded,
                        size: 18,
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.tealPrimary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          office.bestVisitTip,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Services Available at this Office
          if (availableServices.isNotEmpty) ...[
            Text(context.l10n.servicesAtOffice, style: textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Tap any service for eligibility, documents, and guide',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < availableServices.length; i++) ...[
              ListenableBuilder(
                listenable: Listenable.merge([
                  favoritesService,
                  checklistService,
                ]),
                builder: (context, _) => ServiceListCard(
                  service: availableServices[i],
                  collectedCount: checklistService
                      .collectedCountFor(availableServices[i].id),
                  isFavorite:
                      favoritesService.isFavorite(availableServices[i].id),
                  onToggleFavorite: () async {
                    final service = availableServices[i];
                    final added =
                        await favoritesService.toggleFavorite(service.id);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            added
                                ? 'Saved "${service.title}" to favourites.'
                                : 'Removed "${service.title}" from favourites.',
                          ),
                        ),
                      );
                  },
                  onTap: () => Navigator.of(context).pushNamed(
                    AppRoutes.serviceDetail,
                    arguments: availableServices[i],
                  ),
                ),
              ),
              if (i != availableServices.length - 1) const SizedBox(height: 12),
            ],
          ],
          const SizedBox(height: AppSpacing.md),
          Text(
            'Note: Local street addresses and desk phone numbers are reference '
            'directory entries. Confirm exact timings before visiting.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _OfficeSectionCard extends StatelessWidget {
  const _OfficeSectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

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
        padding: AppSpacing.cardPaddingLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color:
                        isDark ? AppColors.darkSurfaceHigh : AppColors.tealSoft,
                    borderRadius: BorderRadius.circular(AppRadii.xs),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: isDark ? AppColors.tealBright : AppColors.tealDark,
                  ),
                ),
                const SizedBox(width: 10),
                Text(title, style: textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _InfoTileRow extends StatelessWidget {
  const _InfoTileRow({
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
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 17,
          color: isDark ? AppColors.tealBright : AppColors.tealPrimary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(
                  text: value,
                  style: TextStyle(color: colorScheme.onSurface),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CopyableContactRow extends StatelessWidget {
  const _CopyableContactRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onCopy,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onCopy;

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
            color: isDark ? AppColors.darkSurfaceHigh : AppColors.navySoft,
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
          child: Icon(
            icon,
            size: 19,
            color: isDark ? AppColors.tealBright : AppColors.navyPrimary,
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Copy $label',
          onPressed: onCopy,
          icon: Icon(
            Icons.copy_rounded,
            size: 18,
            color: isDark ? AppColors.tealBright : AppColors.tealPrimary,
          ),
        ),
      ],
    );
  }
}
