import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../models/government_service.dart';
import '../../routes/app_routes.dart';
import '../../services/document_checklist_service.dart';
import '../../widgets/empty_state_view.dart';

enum _ChecklistFilter {
  all('All'),
  remaining('Remaining'),
  collected('Collected');

  const _ChecklistFilter(this.label);
  final String label;
}

class DocumentChecklistScreen extends StatefulWidget {
  const DocumentChecklistScreen({
    super.key,
    required this.service,
    required this.checklistService,
  });

  final GovernmentService service;
  final DocumentChecklistService checklistService;

  @override
  State<DocumentChecklistScreen> createState() =>
      _DocumentChecklistScreenState();
}

class _DocumentChecklistScreenState extends State<DocumentChecklistScreen> {
  _ChecklistFilter _filter = _ChecklistFilter.all;
  bool _isSaving = false;

  Future<void> _saveProgress() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final saved = await widget.checklistService.saveProgress();
    if (!mounted) return;
    setState(() => _isSaving = false);

    final total = widget.service.requiredDocuments.length;
    final percent =
        widget.checklistService.completionPercentFor(widget.service.id, total);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Checklist progress saved ($percent% complete).'
              : 'Saved for this session ($percent% complete).',
        ),
      ),
    );
  }

  Future<void> _markAll() async {
    await widget.checklistService.markAllCollected(
      widget.service.id,
      widget.service.requiredDocuments.length,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All documents marked as collected.')),
    );
  }

  void _confirmReset() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: AppColors.navySoft,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.refresh_rounded,
            color: AppColors.navyPrimary,
          ),
        ),
        title: const Text('Reset document checklist?'),
        content: const Text(
          'This will clear all collected documents saved for this service.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              widget.checklistService.resetService(widget.service.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Document checklist reset.')),
              );
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _startVisitNote() {
    Navigator.of(context).pushNamed(
      AppRoutes.createNote,
      arguments: widget.service,
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final docs = service.requiredDocuments;
    final total = docs.length;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.checklistService,
      builder: (context, _) {
        final collectedIndices =
            widget.checklistService.collectedIndicesFor(service.id);
        final collectedCount = collectedIndices.length.clamp(0, total);
        final remainingCount = total - collectedCount;
        final progress = total == 0 ? 0.0 : collectedCount / total;
        final percent = (progress * 100).round();
        final allCollected = total > 0 && collectedCount == total;

        final filteredIndices = <int>[
          for (int i = 0; i < total; i++)
            if (_filter == _ChecklistFilter.all ||
                (_filter == _ChecklistFilter.collected &&
                    collectedIndices.contains(i)) ||
                (_filter == _ChecklistFilter.remaining &&
                    !collectedIndices.contains(i)))
              i,
        ];

        return Scaffold(
          appBar: AppBar(
            title: Text(context.l10n.documentChecklistTitle),
            actions: [
              if (collectedCount < total && total > 0)
                TextButton(
                  onPressed: _markAll,
                  child: Text(context.l10n.markAll),
                ),
              if (collectedCount > 0)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: IconButton(
                    tooltip: 'Reset checklist',
                    onPressed: _confirmReset,
                    icon: const Icon(Icons.refresh_rounded),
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
                      onPressed: _isSaving ? null : _saveProgress,
                      icon: const Icon(Icons.save_rounded, size: 19),
                      label: Text(
                        _isSaving
                            ? context.l10n.saving
                            : context.l10n.saveProgress,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _startVisitNote,
                      style: FilledButton.styleFrom(
                        backgroundColor: allCollected
                            ? (isDark
                                ? AppColors.tealBright
                                : AppColors.tealPrimary)
                            : (isDark
                                ? AppColors.tealBright
                                : AppColors.navyPrimary),
                        foregroundColor: isDark
                            ? AppColors.navyDeep
                            : AppColors.pureWhite,
                      ),
                      icon: const Icon(Icons.edit_note_rounded, size: 20),
                      label: Text(context.l10n.startNote),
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
              // Navy-to-Teal Progress Hero Card with Completion Ring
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
                              SizedBox(
                                width: 76,
                                height: 76,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    CircularProgressIndicator(
                                      value: progress,
                                      strokeWidth: 7,
                                      backgroundColor: AppColors.pureWhite
                                          .withValues(alpha: 0.18),
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                        AppColors.tealBright,
                                      ),
                                    ),
                                    Center(
                                      child: Text(
                                        '$percent%',
                                        style: const TextStyle(
                                          color: AppColors.pureWhite,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md + 2),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.pureWhite
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(
                                          AppRadii.pill,
                                        ),
                                      ),
                                      child: Text(
                                        service.categoryLabel.toUpperCase(),
                                        style: const TextStyle(
                                          color: AppColors.tealContainer,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      service.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppColors.pureWhite,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '$collectedCount of $total documents collected',
                                      style: TextStyle(
                                        color: AppColors.pureWhite
                                            .withValues(alpha: 0.86),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md + 2),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 7,
                              backgroundColor:
                                  AppColors.pureWhite.withValues(alpha: 0.18),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.tealBright,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(
                                Icons.cloud_done_rounded,
                                size: 15,
                                color: AppColors.tealContainer,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  context.l10n.autoSaveHint,
                                  style: TextStyle(
                                    color: AppColors.pureWhite
                                        .withValues(alpha: 0.82),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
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

              // All Collected Celebration Banner
              if (allCollected) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.tealBright.withValues(alpha: 0.16)
                        : AppColors.tealSoft,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    border: Border.all(
                      color: AppColors.tealPrimary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.tealPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.verified_rounded,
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
                              'All documents collected (100%)',
                              style: textTheme.titleSmall?.copyWith(
                                color: isDark
                                    ? AppColors.tealBright
                                    : AppColors.tealDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Bring originals and copies to ${service.officeLocation}.',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: Text('${context.l10n.all} ($total)'),
                      selected: _filter == _ChecklistFilter.all,
                      showCheckmark: false,
                      onSelected: (_) =>
                          setState(() => _filter = _ChecklistFilter.all),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilterChip(
                      label:
                          Text('${context.l10n.remaining} ($remainingCount)'),
                      selected: _filter == _ChecklistFilter.remaining,
                      showCheckmark: false,
                      onSelected: (_) =>
                          setState(() => _filter = _ChecklistFilter.remaining),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilterChip(
                      label:
                          Text('${context.l10n.collected} ($collectedCount)'),
                      selected: _filter == _ChecklistFilter.collected,
                      showCheckmark: false,
                      onSelected: (_) =>
                          setState(() => _filter = _ChecklistFilter.collected),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Checklist Items
              if (filteredIndices.isEmpty)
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
                    icon: _filter == _ChecklistFilter.remaining
                        ? Icons.task_alt_rounded
                        : Icons.inbox_outlined,
                    title: _filter == _ChecklistFilter.remaining
                        ? 'Nothing remaining'
                        : 'No documents collected yet',
                    message: _filter == _ChecklistFilter.remaining
                        ? 'Every required document for this service is marked collected.'
                        : 'Tap a document in the All tab to mark it collected.',
                    actionLabel: 'Show All',
                    onAction: () =>
                        setState(() => _filter = _ChecklistFilter.all),
                  ),
                )
              else
                for (int k = 0; k < filteredIndices.length; k++) ...[
                  _ChecklistDocumentCard(
                    number: filteredIndices[k] + 1,
                    title: docs[filteredIndices[k]],
                    isCollected: collectedIndices.contains(filteredIndices[k]),
                    onToggle: () => widget.checklistService.toggleDocument(
                      service.id,
                      filteredIndices[k],
                    ),
                  ),
                  if (k != filteredIndices.length - 1)
                    const SizedBox(height: 10),
                ],
              const SizedBox(height: AppSpacing.lg),

              // Helpful Tip Card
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
                  padding: AppSpacing.cardPadding,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceHigh
                              : AppColors.navySoft,
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                        child: Icon(
                          Icons.lightbulb_rounded,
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
                              'Office Visit Reminder',
                              style: textTheme.titleSmall,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Carry both original documents and self-attested '
                              'photocopies to ${service.officeLocation}.',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ChecklistDocumentCard extends StatelessWidget {
  const _ChecklistDocumentCard({
    required this.number,
    required this.title,
    required this.isCollected,
    required this.onToggle,
  });

  final int number;
  final String title;
  final bool isCollected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isCollected
            ? (isDark
                ? AppColors.tealBright.withValues(alpha: 0.12)
                : AppColors.tealSoft)
            : colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(
          color: isCollected
              ? AppColors.tealPrimary
              : (isDark ? AppColors.darkBorder : AppColors.borderLight),
          width: isCollected ? 1.4 : 1,
        ),
        boxShadow: isCollected ? const [] : AppShadows.softCard(isDark: isDark),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isCollected
                          ? AppColors.tealPrimary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isCollected
                            ? AppColors.tealPrimary
                            : (isDark
                                ? AppColors.darkBorder
                                : AppColors.textMuted),
                        width: 1.8,
                      ),
                    ),
                    child: isCollected
                        ? const Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: AppColors.pureWhite,
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            decoration: isCollected
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            color: isCollected
                                ? colorScheme.onSurfaceVariant
                                : colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              'Document #$number',
                              style: textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: isCollected
                                    ? AppColors.tealPrimary
                                    : (isDark
                                        ? AppColors.darkSurfaceHigh
                                        : AppColors.navySoft),
                                borderRadius:
                                    BorderRadius.circular(AppRadii.pill),
                              ),
                              child: Text(
                                isCollected
                                    ? context.l10n.collected
                                    : context.l10n.needed,
                                style: TextStyle(
                                  color: isCollected
                                      ? AppColors.pureWhite
                                      : (isDark
                                          ? AppColors.tealBright
                                          : AppColors.navyPrimary),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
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
