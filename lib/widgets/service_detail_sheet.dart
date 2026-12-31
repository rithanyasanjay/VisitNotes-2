import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../models/government_service.dart';

void showServiceDetailSheet({
  required BuildContext context,
  required GovernmentService service,
  required VoidCallback onStartVisitNote,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _ServiceDetailSheet(
      service: service,
      onStartVisitNote: () {
        Navigator.of(sheetContext).pop();
        onStartVisitNote();
      },
    ),
  );
}

class _ServiceDetailSheet extends StatelessWidget {
  const _ServiceDetailSheet({
    required this.service,
    required this.onStartVisitNote,
  });

  final GovernmentService service;
  final VoidCallback onStartVisitNote;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accent = isDark ? AppColors.tealBright : service.accentColor;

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
              const SizedBox(height: AppSpacing.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isDark ? 0.18 : 0.10),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Icon(service.icon, size: 28, color: accent),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurfaceHigh
                                : AppColors.tealSoft,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Text(
                            service.categoryLabel,
                            style: textTheme.labelSmall?.copyWith(
                              color: isDark
                                  ? AppColors.tealBright
                                  : AppColors.tealDark,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(service.title, style: textTheme.titleLarge),
                        const SizedBox(height: 2),
                        Text(
                          service.department,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                service.description,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.5,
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
                  border: Border.all(
                    color:
                        isDark ? AppColors.darkBorder : AppColors.borderLight,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _InfoChip(
                        icon: Icons.location_on_rounded,
                        label: 'Desk / Office',
                        value: service.officeLocation,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _InfoChip(
                      icon: Icons.schedule_rounded,
                      label: 'Est. Time',
                      value: service.estimatedTime,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md + 2),
              Row(
                children: [
                  Icon(
                    Icons.checklist_rounded,
                    size: 19,
                    color:
                        isDark ? AppColors.tealBright : AppColors.tealPrimary,
                  ),
                  const SizedBox(width: 8),
                  Text('Required Documents', style: textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 10),
              for (final doc in service.requiredDocuments) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 18,
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.tealPrimary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          doc,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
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
                child: FilledButton.icon(
                  onPressed: onStartVisitNote,
                  icon: const Icon(Icons.edit_note_rounded, size: 22),
                  label: const Text('Start Visit Note'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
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
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 17,
          color: isDark ? AppColors.tealBright : AppColors.tealPrimary,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: textTheme.labelSmall),
              const SizedBox(height: 1),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
