import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../models/government_service.dart';
import '../../routes/app_routes.dart';
import '../../services/document_checklist_service.dart';
import '../../services/favorites_service.dart';
import '../../services/government_services_data.dart';
import '../../services/notifications_service.dart';
import '../../services/visit_notes_service.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/language_switcher.dart';
import '../../widgets/section_header.dart';
import '../../widgets/service_list_card.dart';
import '../../widgets/visit_note_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.notesService,
    required this.checklistService,
    required this.favoritesService,
    required this.notificationsService,
    required this.onNewNote,
    required this.onViewAllNotes,
    required this.onViewSchedule,
  });

  final VisitNotesService notesService;
  final DocumentChecklistService checklistService;
  final FavoritesService favoritesService;
  final NotificationsService notificationsService;
  final VoidCallback onNewNote;
  final VoidCallback onViewAllNotes;
  final VoidCallback onViewSchedule;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openServiceDetails(GovernmentService service) {
    Navigator.of(context).pushNamed(
      AppRoutes.serviceDetail,
      arguments: service,
    );
  }

  void _openCategory(ServiceCategory category) {
    Navigator.of(context).pushNamed(
      AppRoutes.categoryServices,
      arguments: category,
    );
  }

  void _openSearch([String query = '']) {
    Navigator.of(context).pushNamed(
      AppRoutes.searchServices,
      arguments: SearchServicesArgs(initialQuery: query),
    );
  }

  void _openOfficesDirectory() {
    Navigator.of(context).pushNamed(AppRoutes.officesDirectory);
  }

  void _openSavedServices() {
    Navigator.of(context).pushNamed(AppRoutes.savedServices);
  }

  void _openNotifications() {
    Navigator.of(context).pushNamed(
      AppRoutes.notifications,
      arguments: widget.onViewSchedule,
    );
  }

  Future<void> _toggleFavorite(GovernmentService service) async {
    final added = await widget.favoritesService.toggleFavorite(service.id);
    if (!mounted) return;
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
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final hasSearch = _searchController.text.trim().isNotEmpty;
    final displayedServices = GovernmentServicesData.filter(
      query: _searchController.text,
      popularOnly: !hasSearch,
    );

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
                  l10n.homeSubtitle,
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
          ListenableBuilder(
            listenable: widget.favoritesService,
            builder: (context, _) {
              final favCount = widget.favoritesService.count;
              return IconButton(
                tooltip: 'Saved services',
                onPressed: _openSavedServices,
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceHigh
                            : const Color(0xFFFFE4E6),
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                      ),
                      child: Icon(
                        favCount > 0
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 19,
                        color: const Color(0xFFE11D48),
                      ),
                    ),
                    if (favCount > 0)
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
                            '$favCount',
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
              );
            },
          ),
          IconButton(
            tooltip: 'Search services',
            onPressed: () => _openSearch(),
            icon: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceHigh : AppColors.navySoft,
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: Icon(
                Icons.search_rounded,
                size: 20,
                color: isDark ? AppColors.tealBright : AppColors.navyPrimary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: ListenableBuilder(
              listenable: widget.notificationsService,
              builder: (context, _) {
                final unread = widget.notificationsService.unreadCount;
                return IconButton(
                  tooltip: 'Notification centre',
                  onPressed: _openNotifications,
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
                          unread > 0
                              ? Icons.notifications_active_rounded
                              : Icons.notifications_outlined,
                          size: 20,
                          color: isDark
                              ? AppColors.tealBright
                              : AppColors.tealDark,
                        ),
                      ),
                      if (unread > 0)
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
                              '$unread',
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
                );
              },
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          widget.notesService,
          widget.checklistService,
          widget.favoritesService,
        ]),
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
                              const SizedBox(width: 10),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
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
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.verified_rounded,
                                          size: 13,
                                          color: AppColors.tealContainer,
                                        ),
                                        const SizedBox(width: 5),
                                        Flexible(
                                          child: Text(
                                            l10n.homeBadge,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: AppColors.pureWhite,
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.4,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const LanguageSwitcherPill(onDark: true),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md + 2),
                          Text(
                            l10n.homeWelcomeTitle,
                            style: const TextStyle(
                              color: AppColors.pureWhite,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                              height: 1.24,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            l10n.homeWelcomeBody,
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
                                label: l10n.statNotes,
                              ),
                              const SizedBox(width: 10),
                              _HeroStatChip(
                                icon: Icons.flag_rounded,
                                value: '${widget.notesService.followUpCount}',
                                label: l10n.statFollowUps,
                              ),
                              const SizedBox(width: 10),
                              _HeroStatChip(
                                icon: Icons.account_balance_rounded,
                                value:
                                    '${GovernmentServicesData.services.length}',
                                label: l10n.statServices,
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
              // Prominent Search Bar (submits or opens full Search with suggestions & filters)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  boxShadow: AppShadows.softCard(isDark: isDark),
                ),
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (value) => _openSearch(value),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: colorScheme.surface,
                    hintText: l10n.homeSearchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_searchController.text.isNotEmpty)
                          IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          ),
                        IconButton(
                          tooltip: 'Search suggestions & filters',
                          icon: Icon(
                            Icons.tune_rounded,
                            color: isDark
                                ? AppColors.tealBright
                                : AppColors.tealPrimary,
                          ),
                          onPressed: () => _openSearch(_searchController.text),
                        ),
                      ],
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
              // Service Categories Grid (8 categories -> navigates to CategoryServicesScreen)
              SectionHeader(
                title: l10n.serviceCategories,
                subtitle: l10n.serviceCategoriesSub,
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
                  childAspectRatio: 1.5,
                ),
                itemBuilder: (context, index) {
                  final category = GovernmentServicesData.categories[index];
                  return _ServiceCategoryCard(
                    category: category,
                    serviceCount:
                        GovernmentServicesData.countForCategory(category.id),
                    onTap: () => _openCategory(category),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              // Government Offices & Map Directions Card
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: isDark
                      ? null
                      : const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.navyPrimary, AppColors.tealDark],
                        ),
                  color: isDark ? AppColors.darkSurface : null,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  border: isDark
                      ? Border.all(color: AppColors.darkBorder)
                      : null,
                  boxShadow: isDark ? const [] : AppShadows.heroGlow(),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _openOfficesDirectory,
                      child: Padding(
                        padding: AppSpacing.cardPaddingLg,
                        child: Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: AppColors.pureWhite
                                    .withValues(alpha: 0.16),
                                borderRadius:
                                    BorderRadius.circular(AppRadii.md),
                              ),
                              child: const Icon(
                                Icons.account_balance_rounded,
                                color: AppColors.pureWhite,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.officesBannerTitle,
                                    style: const TextStyle(
                                      color: AppColors.pureWhite,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    l10n.officesBannerSub,
                                    style: TextStyle(
                                      color: AppColors.pureWhite
                                          .withValues(alpha: 0.84),
                                      fontSize: 12.5,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: AppColors.pureWhite
                                    .withValues(alpha: 0.16),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_forward_rounded,
                                size: 18,
                                color: AppColors.pureWhite,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              // Popular Government Services
              SectionHeader(
                title: hasSearch
                    ? l10n.searchResults
                    : l10n.popularGovServices,
                subtitle: hasSearch
                    ? l10n.servicesFound(displayedServices.length)
                    : l10n.popularGovServicesSub,
                actionLabel: hasSearch ? l10n.clearSearch : null,
                onAction: hasSearch
                    ? () => setState(() => _searchController.clear())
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
                    title: l10n.noMatchingServices,
                    message: l10n.noMatchingServicesSub,
                    actionLabel: l10n.clearSearch,
                    onAction: () => setState(() => _searchController.clear()),
                  ),
                )
              else
                for (final service in displayedServices) ...[
                  ServiceListCard(
                    service: service,
                    collectedCount:
                        widget.checklistService.collectedCountFor(service.id),
                    isFavorite: widget.favoritesService.isFavorite(service.id),
                    onToggleFavorite: () => _toggleFavorite(service),
                    onTap: () => _openServiceDetails(service),
                  ),
                  const SizedBox(height: 12),
                ],
              const SizedBox(height: AppSpacing.md),
              // Recent Visit Notes Preview
              SectionHeader(
                title: l10n.recentVisitNotes,
                actionLabel: l10n.viewAll,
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
                    title: l10n.noVisitNotesYet,
                    message: l10n.noVisitNotesYetSub,
                    actionLabel: l10n.newNote,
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
    required this.serviceCount,
    required this.onTap,
  });

  final ServiceCategory category;
  final int serviceCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accent = isDark ? AppColors.tealBright : category.accentColor;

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
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: isDark ? 0.16 : 0.10),
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                        child: Icon(category.icon, size: 21, color: accent),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceHigh
                              : AppColors.tealSoft,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Text(
                          '$serviceCount',
                          style: TextStyle(
                            color: isDark
                                ? AppColors.tealBright
                                : AppColors.tealDark,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.categoryName(category.name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall,
                      ),
                      Text(
                        context.l10n.categorySubtitle(
                          category.id,
                          category.subtitle,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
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
