import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../models/government_service.dart';
import '../../routes/app_routes.dart';
import '../../services/guide_progress_service.dart';

class ApplicationGuideScreen extends StatefulWidget {
  const ApplicationGuideScreen({
    super.key,
    required this.service,
    required this.guideProgress,
  });

  final GovernmentService service;
  final GuideProgressService guideProgress;

  @override
  State<ApplicationGuideScreen> createState() => _ApplicationGuideScreenState();
}

class _ApplicationGuideScreenState extends State<ApplicationGuideScreen> {
  int _currentStep = 0;

  List<String> get _steps => widget.service.applicationSteps;

  void _goToStep(int index) {
    if (index < 0 || index >= _steps.length) return;
    setState(() => _currentStep = index);
  }

  void _goPrevious() => _goToStep(_currentStep - 1);

  void _goNext() {
    if (_currentStep < _steps.length - 1) {
      _goToStep(_currentStep + 1);
    } else {
      widget.guideProgress.markStepCompleted(widget.service.id, _currentStep);
      Navigator.of(context).pushNamed(
        AppRoutes.createNote,
        arguments: widget.service,
      );
    }
  }

  String _tipForStep(int stepIndex) {
    final service = widget.service;
    if (stepIndex == 0) {
      return 'Before starting, review the required documents list and note '
          'the office desk (${service.officeLocation}).';
    }
    if (stepIndex == _steps.length - 1) {
      return 'Save your acknowledgement or reference number inside a visit '
          'note so follow-ups stay organized.';
    }
    if (stepIndex == 1 && service.requiredDocuments.isNotEmpty) {
      return 'Keep originals and self-attested copies ready: '
          '${service.requiredDocuments.first}.';
    }
    return 'Expected desk fee: ${service.feeSummary}. Official portal: '
        '${service.officialWebsite}';
  }

  void _confirmReset() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset guide progress?'),
        content: const Text(
          'This clears all completed steps for this government service guide.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              widget.guideProgress.resetService(widget.service.id);
              setState(() => _currentStep = 0);
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Reset'),
          ),
        ],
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
      listenable: widget.guideProgress,
      builder: (context, _) {
        final totalSteps = _steps.length;
        final completedSteps =
            widget.guideProgress.completedStepsFor(service.id);
        final completedCount = completedSteps.length;
        final progress = totalSteps == 0 ? 0.0 : completedCount / totalSteps;
        final percent = (progress * 100).round();
        final isCurrentCompleted = completedSteps.contains(_currentStep);
        final allCompleted = totalSteps > 0 && completedCount == totalSteps;
        final isFirst = _currentStep == 0;
        final isLast = _currentStep == totalSteps - 1;

        return Scaffold(
          appBar: AppBar(
            title: Text(context.l10n.applicationGuideTitle),
            actions: [
              if (completedCount > 0)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: IconButton(
                    tooltip: 'Reset progress',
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
                      onPressed: isFirst ? null : _goPrevious,
                      icon: const Icon(Icons.arrow_back_rounded, size: 19),
                      label: Text(context.l10n.previous),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _goNext,
                      style: FilledButton.styleFrom(
                        backgroundColor: isLast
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
                      icon: Icon(
                        isLast
                            ? Icons.edit_note_rounded
                            : Icons.arrow_forward_rounded,
                        size: 19,
                      ),
                      label: Text(
                        isLast ? context.l10n.startNote : context.l10n.next,
                      ),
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
              // Navy-to-Teal Progress Header Card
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
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.pureWhite
                                      .withValues(alpha: 0.16),
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.sm),
                                ),
                                child: Icon(
                                  service.icon,
                                  color: AppColors.pureWhite,
                                  size: 23,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      service.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppColors.pureWhite,
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      service.department,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: AppColors.tealContainer
                                            .withValues(alpha: 0.92),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md + 2),
                          Row(
                            children: [
                              Text(
                                '$completedCount of $totalSteps completed',
                                style: const TextStyle(
                                  color: AppColors.pureWhite,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.pureWhite
                                      .withValues(alpha: 0.16),
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.pill),
                                ),
                                child: Text(
                                  '$percent%',
                                  style: const TextStyle(
                                    color: AppColors.tealContainer,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 8,
                              backgroundColor:
                                  AppColors.pureWhite.withValues(alpha: 0.18),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.tealBright,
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

              // Horizontal Step Indicator Track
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      for (int i = 0; i < totalSteps; i++) ...[
                        _TimelineDot(
                          number: i + 1,
                          isActive: i == _currentStep,
                          isCompleted: completedSteps.contains(i),
                          onTap: () => _goToStep(i),
                        ),
                        if (i != totalSteps - 1)
                          Expanded(
                            child: Container(
                              height: 3,
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                color: completedSteps.contains(i)
                                    ? AppColors.tealPrimary
                                    : (isDark
                                        ? AppColors.darkBorder
                                        : AppColors.borderLight),
                                borderRadius:
                                    BorderRadius.circular(AppRadii.pill),
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Completion Banner (shown when all steps completed)
              if (allCompleted) ...[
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
                              context.l10n.allStepsCompleted,
                              style: textTheme.titleSmall?.copyWith(
                                color: isDark
                                    ? AppColors.tealBright
                                    : AppColors.tealDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'You are ready to save your visit note or follow-up details.',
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

              // Active Step Focus Card
              if (totalSteps > 0)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    border: Border.all(
                      color: isCurrentCompleted
                          ? AppColors.tealPrimary
                          : (isDark
                              ? AppColors.tealBright
                              : AppColors.navyPrimary),
                      width: 1.6,
                    ),
                    boxShadow: AppShadows.softCard(isDark: isDark),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkSurfaceHigh
                                    : AppColors.navySoft,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.pill),
                              ),
                              child: Text(
                                'STEP ${_currentStep + 1} OF $totalSteps',
                                style: TextStyle(
                                  color: isDark
                                      ? AppColors.tealBright
                                      : AppColors.navyPrimary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isCurrentCompleted
                                    ? (isDark
                                        ? AppColors.tealBright
                                            .withValues(alpha: 0.18)
                                        : AppColors.tealSoft)
                                    : (isDark
                                        ? AppColors.darkSurfaceHigh
                                        : AppColors.offWhiteCanvas),
                                borderRadius:
                                    BorderRadius.circular(AppRadii.pill),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isCurrentCompleted
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    size: 14,
                                    color: isCurrentCompleted
                                        ? (isDark
                                            ? AppColors.tealBright
                                            : AppColors.tealDark)
                                        : colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isCurrentCompleted
                                        ? 'Completed'
                                        : 'In progress',
                                    style: TextStyle(
                                      color: isCurrentCompleted
                                          ? (isDark
                                              ? AppColors.tealBright
                                              : AppColors.tealDark)
                                          : colorScheme.onSurfaceVariant,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md + 2),
                        Text(
                          _steps[_currentStep],
                          style: textTheme.titleLarge?.copyWith(
                            fontSize: 20,
                            height: 1.32,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurfaceHigh
                                : AppColors.offWhiteCanvas,
                            borderRadius: BorderRadius.circular(AppRadii.md),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.lightbulb_rounded,
                                size: 19,
                                color: isDark
                                    ? AppColors.tealBright
                                    : AppColors.tealPrimary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _tipForStep(_currentStep),
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md + 4),
                        SizedBox(
                          width: double.infinity,
                          child: isCurrentCompleted
                              ? OutlinedButton.icon(
                                  onPressed: () => widget.guideProgress
                                      .toggleStep(service.id, _currentStep),
                                  icon: const Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.tealPrimary,
                                  ),
                                  label: Text(context.l10n.completedUndo),
                                )
                              : FilledButton.icon(
                                  onPressed: () => widget.guideProgress
                                      .toggleStep(service.id, _currentStep),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: isDark
                                        ? AppColors.tealBright
                                        : AppColors.tealPrimary,
                                    foregroundColor: isDark
                                        ? AppColors.navyDeep
                                        : AppColors.pureWhite,
                                  ),
                                  icon: const Icon(Icons.check_rounded),
                                  label: Text(context.l10n.markStepCompleted),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),

              // Visual Vertical Timeline Overview
              Text(context.l10n.fullStepTimeline, style: textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Tap any step to jump directly to its instructions',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm + 4),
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
                      for (int i = 0; i < totalSteps; i++)
                        _TimelineRow(
                          stepNumber: i + 1,
                          instruction: _steps[i],
                          isActive: i == _currentStep,
                          isCompleted: completedSteps.contains(i),
                          isLast: i == totalSteps - 1,
                          onTap: () => _goToStep(i),
                          onToggleComplete: () =>
                              widget.guideProgress.toggleStep(service.id, i),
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

class _TimelineDot extends StatelessWidget {
  const _TimelineDot({
    required this.number,
    required this.isActive,
    required this.isCompleted,
    required this.onTap,
  });

  final int number;
  final bool isActive;
  final bool isCompleted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isCompleted
        ? AppColors.tealPrimary
        : isActive
            ? (isDark ? AppColors.tealBright : AppColors.navyPrimary)
            : (isDark ? AppColors.darkSurfaceHigh : AppColors.offWhiteCanvas);
    final fgColor = isCompleted || isActive
        ? (isDark && isActive && !isCompleted
            ? AppColors.navyDeep
            : AppColors.pureWhite)
        : (isDark ? AppColors.darkTextSecondary : AppColors.textMuted);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: isActive ? 34 : 28,
        height: isActive ? 34 : 28,
        decoration: BoxDecoration(
          color: bgColor,
          shape: BoxShape.circle,
          border: isActive
              ? Border.all(
                  color: AppColors.tealBright.withValues(alpha: 0.45),
                  width: 3,
                )
              : Border.all(
                  color: isCompleted
                      ? AppColors.tealPrimary
                      : (isDark
                          ? AppColors.darkBorder
                          : AppColors.borderLight),
                ),
        ),
        child: Center(
          child: isCompleted
              ? const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: AppColors.pureWhite,
                )
              : Text(
                  '$number',
                  style: TextStyle(
                    color: fgColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
        ),
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.stepNumber,
    required this.instruction,
    required this.isActive,
    required this.isCompleted,
    required this.isLast,
    required this.onTap,
    required this.onToggleComplete,
  });

  final int stepNumber;
  final String instruction;
  final bool isActive;
  final bool isCompleted;
  final bool isLast;
  final VoidCallback onTap;
  final VoidCallback onToggleComplete;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              GestureDetector(
                onTap: onToggleComplete,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppColors.tealPrimary
                        : isActive
                            ? (isDark
                                ? AppColors.tealBright
                                : AppColors.navyPrimary)
                            : (isDark
                                ? AppColors.darkSurfaceHigh
                                : AppColors.navySoft),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: isCompleted
                        ? const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: AppColors.pureWhite,
                          )
                        : Text(
                            '$stepNumber',
                            style: TextStyle(
                              color: isActive
                                  ? (isDark
                                      ? AppColors.navyDeep
                                      : AppColors.pureWhite)
                                  : (isDark
                                      ? AppColors.tealBright
                                      : AppColors.navyPrimary),
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: isCompleted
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
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: Material(
                color: isActive
                    ? (isDark
                        ? AppColors.tealBright.withValues(alpha: 0.12)
                        : AppColors.tealSoft)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadii.sm),
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isActive ? 10 : 4,
                      vertical: isActive ? 8 : 4,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            instruction,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: isActive
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              decoration: isCompleted
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: isCompleted
                                  ? colorScheme.onSurfaceVariant
                                  : colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 28,
                            minHeight: 28,
                          ),
                          tooltip: isCompleted
                              ? 'Mark step incomplete'
                              : 'Mark step complete',
                          onPressed: onToggleComplete,
                          icon: Icon(
                            isCompleted
                                ? Icons.check_circle_rounded
                                : Icons.circle_outlined,
                            size: 19,
                            color: isCompleted
                                ? AppColors.tealPrimary
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
