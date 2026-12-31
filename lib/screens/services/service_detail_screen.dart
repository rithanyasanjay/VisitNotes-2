import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../models/government_service.dart';
import '../../routes/app_routes.dart';
import '../../services/document_checklist_service.dart';
import '../../services/favorites_service.dart';
import '../../services/government_offices_data.dart';
import '../../services/guide_progress_service.dart';
import '../../widgets/office_map_card.dart';
import '../../widgets/status_badge.dart';
import '../offices/office_detail_screen.dart';

class ServiceDetailScreen extends StatefulWidget {
  const ServiceDetailScreen({
    super.key,
    required this.service,
    required this.guideProgress,
    required this.checklistService,
    required this.favoritesService,
  });

  final GovernmentService service;
  final GuideProgressService guideProgress;
  final DocumentChecklistService checklistService;
  final FavoritesService favoritesService;

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  void _toggleDoc(int index) {
    widget.checklistService.toggleDocument(widget.service.id, index);
  }

  void _openDocumentChecklist() {
    Navigator.of(context).pushNamed(
      AppRoutes.documentChecklist,
      arguments: widget.service,
    );
  }

  Future<void> _copyWebsite() async {
    await Clipboard.setData(ClipboardData(text: widget.service.officialWebsite));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied ${widget.service.officialWebsite}'),
      ),
    );
  }

  void _startVisitNote() {
    Navigator.of(context).pushNamed(
      AppRoutes.createNote,
      arguments: widget.service,
    );
  }

  void _openApplicationGuide() {
    Navigator.of(context).pushNamed(
      AppRoutes.applicationGuide,
      arguments: widget.service,
    );
  }

  Future<void> _toggleFavorite() async {
    final added =
        await widget.favoritesService.toggleFavorite(widget.service.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? 'Saved "${widget.service.title}" to favourites.'
                : 'Removed "${widget.service.title}" from favourites.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.checklistService,
        widget.favoritesService,
      ]),
      builder: (context, _) {
        final totalDocs = service.requiredDocuments.length;
        final checkedDocs =
            widget.checklistService.collectedIndicesFor(service.id);
        final readyDocs = checkedDocs.length.clamp(0, totalDocs);
        final progress = totalDocs == 0 ? 0.0 : readyDocs / totalDocs;
        final percent = (progress * 100).round();
        final isFavorite = widget.favoritesService.isFavorite(service.id);

        return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.categoryName(service.categoryLabel)),
        actions: [
          IconButton(
            tooltip: isFavorite
                ? 'Remove from saved services'
                : 'Save to favourites',
            onPressed: _toggleFavorite,
            icon: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceHigh
                    : const Color(0xFFFFE4E6),
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                size: 20,
                color: const Color(0xFFE11D48),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: IconButton(
              tooltip: 'Copy official website',
              onPressed: _copyWebsite,
              icon: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color:
                      isDark ? AppColors.darkSurfaceHigh : AppColors.tealSoft,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: Icon(
                  Icons.link_rounded,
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$readyDocs of $totalDocs docs ready • $percent%',
                      style: textTheme.labelMedium?.copyWith(
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.tealDark,
                      ),
                    ),
                    Text(
                      service.estimatedTime,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: _startVisitNote,
                icon: const Icon(Icons.edit_note_rounded, size: 20),
                label: Text(context.l10n.startVisitNote),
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
          // Navy-to-Teal Service Hero Card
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
                  right: -30,
                  top: -30,
                  child: Container(
                    width: 136,
                    height: 136,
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
                              service.icon,
                              color: AppColors.pureWhite,
                              size: 28,
                            ),
                          ),
                          const Spacer(),
                          CategoryPill(
                            label: service.categoryLabel,
                            onDark: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        service.title,
                        style: const TextStyle(
                          color: AppColors.pureWhite,
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        service.department,
                        style: TextStyle(
                          color:
                              AppColors.tealContainer.withValues(alpha: 0.95),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _HeroMetaPill(
                            icon: Icons.location_on_rounded,
                            label: service.officeLocation,
                          ),
                          _HeroMetaPill(
                            icon: Icons.schedule_rounded,
                            label: service.estimatedTime,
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

          // 1. Service Description
          _DetailSectionCard(
            icon: Icons.info_outline_rounded,
            title: context.l10n.serviceDescription,
            child: Text(
              service.description,
              style: textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.55,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // 2. Eligibility
          _DetailSectionCard(
            icon: Icons.verified_user_rounded,
            title: context.l10n.eligibility,
            child: Column(
              children: [
                for (int i = 0; i < service.eligibility.length; i++) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        margin: const EdgeInsets.only(top: 1),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceHigh
                              : AppColors.navySoft,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: isDark
                              ? AppColors.tealBright
                              : AppColors.navyPrimary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          service.eligibility[i],
                          style: textTheme.bodyMedium?.copyWith(height: 1.45),
                        ),
                      ),
                    ],
                  ),
                  if (i != service.eligibility.length - 1)
                    const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // 3. Required Documents (Interactive Checklist)
          _DetailSectionCard(
            icon: Icons.checklist_rounded,
            title: context.l10n.requiredDocuments,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: readyDocs == totalDocs && totalDocs > 0
                    ? AppColors.tealPrimary
                    : (isDark ? AppColors.darkSurfaceHigh : AppColors.tealSoft),
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              child: Text(
                '$readyDocs / $totalDocs • $percent%',
                style: TextStyle(
                  color: readyDocs == totalDocs && totalDocs > 0
                      ? AppColors.pureWhite
                      : (isDark ? AppColors.tealBright : AppColors.tealDark),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: isDark
                        ? AppColors.darkSurfaceHigh
                        : AppColors.offWhiteCanvas,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isDark ? AppColors.tealBright : AppColors.tealPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tap documents to mark collected (saved automatically)',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                for (int i = 0; i < totalDocs; i++) ...[
                  Material(
                    color: checkedDocs.contains(i)
                        ? (isDark
                            ? AppColors.tealBright.withValues(alpha: 0.14)
                            : AppColors.tealSoft)
                        : (isDark
                            ? AppColors.darkSurfaceHigh
                            : AppColors.offWhiteCanvas),
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                      onTap: () => _toggleDoc(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              checkedDocs.contains(i)
                                  ? Icons.check_box_rounded
                                  : Icons.check_box_outline_blank_rounded,
                              size: 21,
                              color: checkedDocs.contains(i)
                                  ? (isDark
                                      ? AppColors.tealBright
                                      : AppColors.tealPrimary)
                                  : colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                service.requiredDocuments[i],
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                  decoration: checkedDocs.contains(i)
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                  color: checkedDocs.contains(i)
                                      ? colorScheme.onSurfaceVariant
                                      : colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (i != totalDocs - 1) const SizedBox(height: 8),
                ],
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _openDocumentChecklist,
                    icon: const Icon(Icons.fact_check_rounded, size: 19),
                    label: Text(
                      readyDocs > 0 && readyDocs < totalDocs
                          ? '${context.l10n.openDocumentChecklist} ($percent%)'
                          : context.l10n.openDocumentChecklist,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // 4. Application Process (Numbered Timeline + Interactive Guide CTA)
          ListenableBuilder(
            listenable: widget.guideProgress,
            builder: (context, _) {
              final completedCount =
                  widget.guideProgress.completedCountFor(service.id);
              final totalSteps = service.applicationSteps.length;
              return _DetailSectionCard(
                icon: Icons.format_list_numbered_rounded,
                title: context.l10n.applicationProcess,
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: completedCount == totalSteps && totalSteps > 0
                        ? AppColors.tealPrimary
                        : (isDark
                            ? AppColors.darkSurfaceHigh
                            : AppColors.tealSoft),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    '$completedCount / $totalSteps done',
                    style: TextStyle(
                      color: completedCount == totalSteps && totalSteps > 0
                          ? AppColors.pureWhite
                          : (isDark
                              ? AppColors.tealBright
                              : AppColors.tealDark),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    for (int i = 0; i < totalSteps; i++) ...[
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Column(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: widget.guideProgress
                                            .isStepCompleted(service.id, i)
                                        ? AppColors.tealPrimary
                                        : (isDark
                                            ? AppColors.tealBright
                                            : AppColors.navyPrimary),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: widget.guideProgress
                                            .isStepCompleted(service.id, i)
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 16,
                                            color: AppColors.pureWhite,
                                          )
                                        : Text(
                                            '${i + 1}',
                                            style: TextStyle(
                                              color: isDark
                                                  ? AppColors.navyDeep
                                                  : AppColors.pureWhite,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                  ),
                                ),
                                if (i != totalSteps - 1)
                                  Expanded(
                                    child: Container(
                                      width: 2,
                                      margin: const EdgeInsets.symmetric(
                                        vertical: 4,
                                      ),
                                      color: widget.guideProgress
                                              .isStepCompleted(service.id, i)
                                          ? AppColors.tealPrimary
                                          : (isDark
                                              ? AppColors.darkBorder
                                              : AppColors.borderLight),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  top: 3,
                                  bottom: i == totalSteps - 1 ? 0 : 14,
                                ),
                                child: Text(
                                  service.applicationSteps[i],
                                  style: textTheme.bodyMedium?.copyWith(
                                    height: 1.45,
                                    decoration: widget.guideProgress
                                            .isStepCompleted(service.id, i)
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _openApplicationGuide,
                        icon: const Icon(Icons.alt_route_rounded, size: 19),
                        label: Text(
                          completedCount > 0 && completedCount < totalSteps
                              ? context.l10n.continueStepGuide
                              : context.l10n.openStepGuide,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),

          // 5. Fees Card
          _DetailSectionCard(
            icon: Icons.payments_rounded,
            title: context.l10n.feesAndCharges,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceHigh : AppColors.tealSoft,
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(
                  color: isDark
                      ? AppColors.darkBorder
                      : AppColors.tealPrimary.withValues(alpha: 0.25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.feeSummary,
                    style: textTheme.titleMedium?.copyWith(
                      color:
                          isDark ? AppColors.tealBright : AppColors.navyPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    service.feeNotes,
                    style: textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.tealDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // 6. Official Website Card
          _DetailSectionCard(
            icon: Icons.public_rounded,
            title: context.l10n.officialWebsite,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceHigh
                    : AppColors.offWhiteCanvas,
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.borderLight,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.tealBright.withValues(alpha: 0.16)
                          : AppColors.navySoft,
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    child: Icon(
                      Icons.verified_rounded,
                      size: 20,
                      color: isDark
                          ? AppColors.tealBright
                          : AppColors.navyPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.officialGovPortal,
                          style: textTheme.labelSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          service.officialWebsite,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            color: isDark
                                ? AppColors.tealBright
                                : AppColors.tealDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _copyWebsite,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: Text(context.l10n.copy),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // 7. Government Office Info & Map Directions Card
          Builder(
            builder: (context) {
              final office = GovernmentOfficesData.forService(service);
              return _DetailSectionCard(
                icon: Icons.account_balance_rounded,
                title: context.l10n.govOfficeDirections,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      office.officeName,
                      style: textTheme.titleSmall?.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      office.departmentName,
                      style: textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.tealDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _OfficeInfoLine(
                      icon: Icons.location_on_rounded,
                      text: office.address,
                    ),
                    const SizedBox(height: 8),
                    _OfficeInfoLine(
                      icon: Icons.phone_rounded,
                      text: '${office.contactNumber} • ${office.helplineNumber}',
                    ),
                    const SizedBox(height: 8),
                    _OfficeInfoLine(
                      icon: Icons.schedule_rounded,
                      text: office.workingHoursSummary,
                    ),
                    const SizedBox(height: 14),
                    OfficeMapCard(
                      office: office,
                      height: 136,
                      compact: true,
                      onGetDirections: () => showOfficeDirectionsSheet(
                        context: context,
                        office: office,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).pushNamed(
                          AppRoutes.officeDetail,
                          arguments: office,
                        ),
                        icon: const Icon(Icons.business_rounded, size: 18),
                        label: Text(context.l10n.viewFullOfficeInfo),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
      },
    );
  }
}

class _OfficeInfoLine extends StatelessWidget {
  const _OfficeInfoLine({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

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
          size: 16,
          color: isDark ? AppColors.tealBright : AppColors.tealPrimary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroMetaPill extends StatelessWidget {
  const _HeroMetaPill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
          Icon(icon, size: 14, color: AppColors.tealContainer),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.pureWhite,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSectionCard extends StatelessWidget {
  const _DetailSectionCard({
    required this.icon,
    required this.title,
    required this.child,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final Widget child;
  final Widget? trailing;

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
                Expanded(child: Text(title, style: textTheme.titleMedium)),
                if (trailing != null) trailing!,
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
