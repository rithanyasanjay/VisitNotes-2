import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/government_service.dart';
import '../../routes/app_routes.dart';
import '../../services/government_services_data.dart';
import '../../services/visit_notes_service.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/section_header.dart';
import '../../widgets/service_detail_sheet.dart';
import '../../widgets/visit_note_card.dart';

class HomeScreen extends StatefulWidget {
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
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategoryId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openServiceDetails(GovernmentService service) {
    showServiceDetailSheet(
      context: context,
      service: service,
      onStartVisitNote: () => Navigator.of(context).pushNamed(
        AppRoutes.createNote,
        arguments: service,
      ),
    );
  }

  void _toggleCategory(String categoryId) {
    setState(() {
      _selectedCategoryId =
          _selectedCategoryId == categoryId ? null : categoryId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final hasFilter =
        _searchController.text.trim().isNotEmpty || _selectedCategoryId != null;
    final displayedServices = GovernmentServicesData.filter(
      query: _searchController.text,
      categoryId: _selectedCategoryId,
      popularOnly: !hasFilter,
    );

    final selectedCategoryName = _selectedCategoryId == null
        ? null
        : GovernmentServicesData.categories
            .firstWhere((c) => c.id == _selectedCategoryId)
            .name;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const AppLogo(size: 38),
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
                  'Public Office Guide',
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
              tooltip: 'Upcoming schedule',
              onPressed: widget.onViewSchedule,
              icon: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color:
                      isDark ? AppColors.darkSurfaceHigh : AppColors.tealSoft,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: Icon(
                  Icons.event_note_rounded,
                  size: 20,
                  color: isDark ? AppColors.tealBright : AppColors.tealDark,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.notesService,
        builder: (context, _) {
          final recentNotes = widget.notesService.recentNotes;

          return ListView(
            padding: AppSpacing.screenPadding,
            children: [
              // Welcome Hero Banner with App Logo & Mini Stats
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
                      right: -32,
                      top: -32,
                      child: Container(
                        width: 148,
                        height: 148,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.tealBright.withValues(alpha: 0.16),
                        ),
                      ),
                    ),
                    Positioned(
                      left: -28,
                      bottom: -44,
                      child: Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.pureWhite.withValues(alpha: 0.06),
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
                              const AppLogo(size: 46, onDark: true),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.pureWhite
                                        .withValues(alpha: 0.14),
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.pill),
                                    border: Border.all(
                                      color: AppColors.pureWhite
                                          .withValues(alpha: 0.22),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.verified_rounded,
                                        size: 13,
                                        color: AppColors.tealContainer,
                                      ),
                                      SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          'SMART PUBLIC OFFICE ASSISTANT',
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: AppColors.pureWhite,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.65,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md + 2),
                          const Text(
                            'Welcome back!\nPlan your next office visit.',
                            style: TextStyle(
                              color: AppColors.pureWhite,
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.45,
                              height: 1.22,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Explore government services, check required '
                            'documents, and log every visit note in one place.',
                            style: TextStyle(
                              color:
                                  AppColors.pureWhite.withValues(alpha: 0.86),
                              fontSize: 13.5,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md + 2),
                          Row(
                            children: [
                              _HeroStatChip(
                                icon: Icons.sticky_note_2_rounded,
                                value: '${widget.notesService.totalCount}',
                                label: 'Notes',
                              ),
                              const SizedBox(width: 10),
                              _HeroStatChip(
                                icon: Icons.flag_rounded,
                                value: '${widget.notesService.followUpCount}',
                                label: 'Follow-ups',
                              ),
                              const SizedBox(width: 10),
                              _HeroStatChip(
                                icon: Icons.account_balance_rounded,
                                value:
                                    '${GovernmentServicesData.services.length}',
                                label: 'Services',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md + 2),
              // Prominent Search Bar
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  boxShadow: AppShadows.softCard(isDark: isDark),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: colorScheme.surface,
                    hintText: 'Search government services or offices...',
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
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      borderSide: BorderSide(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.borderLight,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      borderSide: BorderSide(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.borderLight,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      borderSide: BorderSide(
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.tealPrimary,
                        width: 1.8,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              // Service Categories Grid
              SectionHeader(
                title: 'Service Categories',
                subtitle: 'Tap a category to filter services',
                actionLabel: _selectedCategoryId == null ? null : 'Clear',
                onAction: _selectedCategoryId == null
                    ? null
                    : () => setState(() => _selectedCategoryId = null),
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: GovernmentServicesData.categories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.55,
                ),
                itemBuilder: (context, index) {
                  final category = GovernmentServicesData.categories[index];
                  final isSelected = _selectedCategoryId == category.id;
                  return _ServiceCategoryCard(
                    category: category,
                    isSelected: isSelected,
                    onTap: () => _toggleCategory(category.id),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              // Popular Government Services
              SectionHeader(
                title: selectedCategoryName != null
                    ? selectedCategoryName
                    : _searchController.text.trim().isNotEmpty
                        ? 'Search Results'
                        : 'Popular Government Services',
                subtitle: hasFilter
                    ? '${displayedServices.length} ${displayedServices.length == 1 ? 'service' : 'services'} found'
                    : 'Tap any service to view required documents',
                actionLabel: hasFilter ? 'Show popular' : null,
                onAction: hasFilter
                    ? () => setState(() {
                          _searchController.clear();
                          _selectedCategoryId = null;
                        })
                    : null,
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              if (displayedServices.isEmpty)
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
                    icon: Icons.manage_search_rounded,
                    title: 'No matching services',
                    message:
                        'Try another keyword or clear your category filter.',
                    actionLabel: 'Reset Filters',
                    onAction: () => setState(() {
                      _searchController.clear();
                      _selectedCategoryId = null;
                    }),
                  ),
                )
              else
                for (final service in displayedServices) ...[
                  _PopularServiceCard(
                    service: service,
                    onTap: () => _openServiceDetails(service),
                  ),
                  const SizedBox(height: 12),
                ],
              const SizedBox(height: AppSpacing.md),
              // Recent Visit Notes Preview
              SectionHeader(
                title: 'Recent Visit Notes',
                actionLabel: 'View all',
                onAction: widget.onViewAllNotes,
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              if (recentNotes.isEmpty)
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
                    icon: Icons.note_add_rounded,
                    title: 'No visit notes yet',
                    message:
                        'Create your first visit note to start tracking updates.',
                    actionLabel: 'New Note',
                    onAction: widget.onNewNote,
                  ),
                )
              else
                for (final note in recentNotes.take(2)) ...[
                  VisitNoteCard(
                    note: note,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.noteDetail,
                      arguments: note,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _HeroStatChip extends StatelessWidget {
  const _HeroStatChip({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.pureWhite.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: AppColors.pureWhite.withValues(alpha: 0.18),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: AppColors.tealContainer),
            const SizedBox(width: 6),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      color: AppColors.pureWhite,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.pureWhite.withValues(alpha: 0.80),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceCategoryCard extends StatelessWidget {
  const _ServiceCategoryCard({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final ServiceCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accent = isDark ? AppColors.tealBright : category.accentColor;

    final bgColor = isSelected
        ? (isDark ? AppColors.tealBright : AppColors.navyPrimary)
        : colorScheme.surface;
    final titleColor = isSelected
        ? (isDark ? AppColors.navyDeep : AppColors.pureWhite)
        : colorScheme.onSurface;
    final subtitleColor = isSelected
        ? (isDark
            ? AppColors.navyDeep.withValues(alpha: 0.78)
            : AppColors.pureWhite.withValues(alpha: 0.78))
        : colorScheme.onSurfaceVariant;
    final iconBg = isSelected
        ? (isDark
            ? AppColors.navyDeep.withValues(alpha: 0.14)
            : AppColors.pureWhite.withValues(alpha: 0.16))
        : accent.withValues(alpha: isDark ? 0.16 : 0.10);
    final iconColor = isSelected
        ? (isDark ? AppColors.navyDeep : AppColors.tealContainer)
        : accent;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(
          color: isSelected
              ? bgColor
              : (isDark ? AppColors.darkBorder : AppColors.borderLight),
          width: isSelected ? 1.5 : 1,
        ),
        boxShadow: isSelected
            ? AppShadows.heroGlow()
            : AppShadows.softCard(isDark: isDark),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: iconBg,
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                        child: Icon(category.icon, size: 20, color: iconColor),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: iconBg,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Text(
                          '${category.serviceCount}',
                          style: TextStyle(
                            color: iconColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          color: titleColor,
                        ),
                      ),
                      Text(
                        category.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: subtitleColor,
                          fontSize: 11.5,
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

class _PopularServiceCard extends StatelessWidget {
  const _PopularServiceCard({
    required this.service,
    required this.onTap,
  });

  final GovernmentService service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accent = isDark ? AppColors.tealBright : service.accentColor;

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
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isDark ? 0.16 : 0.10),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Icon(service.icon, size: 25, color: accent),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          service.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall?.copyWith(
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          service.department,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? AppColors.tealBright
                                : AppColors.tealDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            _ServiceMetaTag(
                              icon: Icons.schedule_rounded,
                              label: service.estimatedTime,
                            ),
                            _ServiceMetaTag(
                              icon: Icons.description_outlined,
                              label: '${service.requiredDocuments.length} docs',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceHigh
                          : AppColors.offWhiteCanvas,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 13,
                      color: colorScheme.onSurfaceVariant,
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

class _ServiceMetaTag extends StatelessWidget {
  const _ServiceMetaTag({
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceHigh : AppColors.offWhiteCanvas,
        borderRadius: BorderRadius.circular(AppRadii.xs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
