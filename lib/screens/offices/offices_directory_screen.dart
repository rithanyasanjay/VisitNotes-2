import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../models/government_office.dart';
import '../../routes/app_routes.dart';
import '../../services/government_offices_data.dart';
import '../../services/government_services_data.dart';
import '../../widgets/empty_state_view.dart';
import 'office_detail_screen.dart';

class OfficesDirectoryScreen extends StatefulWidget {
  const OfficesDirectoryScreen({super.key});

  @override
  State<OfficesDirectoryScreen> createState() => _OfficesDirectoryScreenState();
}

class _OfficesDirectoryScreenState extends State<OfficesDirectoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategoryId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openOffice(GovernmentOffice office) {
    Navigator.of(context).pushNamed(
      AppRoutes.officeDetail,
      arguments: office,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final offices = GovernmentOfficesData.filter(
      query: _searchController.text,
      categoryId: _selectedCategoryId,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.govOfficesTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color:
                      isDark ? AppColors.darkSurfaceHigh : AppColors.tealSoft,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  '${offices.length} offices',
                  style: textTheme.labelSmall?.copyWith(
                    color: isDark ? AppColors.tealBright : AppColors.tealDark,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: colorScheme.surface,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: context.l10n.searchOfficesHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      FilterChip(
                        label: Text(context.l10n.all),
                        selected: _selectedCategoryId == null,
                        showCheckmark: false,
                        onSelected: (_) =>
                            setState(() => _selectedCategoryId = null),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      for (final category
                          in GovernmentServicesData.categories) ...[
                        FilterChip(
                          label: Text(context.l10n.categoryName(category.name)),
                          selected: _selectedCategoryId == category.id,
                          showCheckmark: false,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategoryId =
                                  selected ? category.id : null;
                            });
                          },
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: offices.isEmpty
                ? EmptyStateView(
                    icon: Icons.location_off_rounded,
                    title: 'No matching offices',
                    message: 'Try another keyword or clear your filters.',
                    actionLabel: 'Reset Filters',
                    onAction: () => setState(() {
                      _searchController.clear();
                      _selectedCategoryId = null;
                    }),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.xl,
                    ),
                    itemCount: offices.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final office = offices[index];
                      return _OfficeDirectoryCard(
                        office: office,
                        onTap: () => _openOffice(office),
                        onDirections: () => showOfficeDirectionsSheet(
                          context: context,
                          office: office,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _OfficeDirectoryCard extends StatelessWidget {
  const _OfficeDirectoryCard({
    required this.office,
    required this.onTap,
    required this.onDirections,
  });

  final GovernmentOffice office;
  final VoidCallback onTap;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accent = isDark ? AppColors.tealBright : office.accentColor;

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
              padding: AppSpacing.cardPaddingLg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: isDark ? 0.16 : 0.10),
                          borderRadius: BorderRadius.circular(AppRadii.md),
                        ),
                        child: Icon(office.icon, size: 24, color: accent),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              office.officeName,
                              style: textTheme.titleMedium,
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
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 16,
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.tealPrimary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          office.address,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      _OfficeBadge(
                        icon: Icons.schedule_rounded,
                        label: office.workingHoursSummary,
                      ),
                      _OfficeBadge(
                        icon: Icons.phone_rounded,
                        label: office.contactNumber,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onTap,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 42),
                          ),
                          icon: const Icon(Icons.info_outline_rounded, size: 17),
                          label: Text(context.l10n.officeDetails),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: onDirections,
                          style: FilledButton.styleFrom(
                            backgroundColor: isDark
                                ? AppColors.tealBright
                                : AppColors.tealPrimary,
                            foregroundColor: isDark
                                ? AppColors.navyDeep
                                : AppColors.pureWhite,
                            minimumSize: const Size(0, 42),
                          ),
                          icon: const Icon(Icons.directions_rounded, size: 18),
                          label: Text(context.l10n.directions),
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

class _OfficeBadge extends StatelessWidget {
  const _OfficeBadge({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceHigh : AppColors.offWhiteCanvas,
        borderRadius: BorderRadius.circular(AppRadii.xs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12.5,
            color: isDark ? AppColors.tealBright : AppColors.navyPrimary,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
