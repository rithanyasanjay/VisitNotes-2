import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../models/government_service.dart';
import '../../routes/app_routes.dart';
import '../../services/document_checklist_service.dart';
import '../../services/favorites_service.dart';
import '../../services/government_services_data.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/service_list_card.dart';

class CategoryServicesScreen extends StatefulWidget {
  const CategoryServicesScreen({
    super.key,
    required this.category,
    required this.checklistService,
    required this.favoritesService,
  });

  final ServiceCategory category;
  final DocumentChecklistService checklistService;
  final FavoritesService favoritesService;

  @override
  State<CategoryServicesScreen> createState() => _CategoryServicesScreenState();
}

class _CategoryServicesScreenState extends State<CategoryServicesScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final Listenable _mergedServiceState;

  @override
  void initState() {
    super.initState();
    _mergedServiceState = Listenable.merge([
      widget.checklistService,
      widget.favoritesService,
    ]);
  }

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

  void _openCustomNote() {
    Navigator.of(context).pushNamed(AppRoutes.createNote);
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
    final services = GovernmentServicesData.filter(
      categoryId: widget.category.id,
      query: _searchController.text,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.categoryName(widget.category.name)),
      ),
      floatingActionButton: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.md),
          boxShadow: AppShadows.tealGlow(),
        ),
        child: FloatingActionButton.extended(
          onPressed: _openCustomNote,
          elevation: 0,
          icon: const Icon(Icons.add_rounded, size: 22),
          label: Text(l10n.newNote),
        ),
      ),
      body: ListenableBuilder(
        listenable: _mergedServiceState,
        builder: (context, _) => ListView(
          padding: AppSpacing.screenPadding,
          children: [
          // Category Hero Header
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
                    width: 124,
                    height: 124,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.tealBright.withValues(alpha: 0.16),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.pureWhite.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          border: Border.all(
                            color: AppColors.pureWhite.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Icon(
                          widget.category.icon,
                          color: AppColors.pureWhite,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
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
                                color:
                                    AppColors.pureWhite.withValues(alpha: 0.16),
                                borderRadius:
                                    BorderRadius.circular(AppRadii.pill),
                              ),
                              child: Text(
                                '${GovernmentServicesData.countForCategory(widget.category.id)} SERVICES',
                                style: const TextStyle(
                                  color: AppColors.tealContainer,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.categoryName(widget.category.name),
                              style: const TextStyle(
                                color: AppColors.pureWhite,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.category.description,
                              style: TextStyle(
                                color:
                                    AppColors.pureWhite.withValues(alpha: 0.86),
                                fontSize: 13.5,
                                height: 1.45,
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
          // Scoped Search Bar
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
                hintText:
                    '${l10n.searchServicesTitle} — ${l10n.categoryName(widget.category.name)}...',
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
                    color:
                        isDark ? AppColors.darkBorder : AppColors.borderLight,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  borderSide: BorderSide(
                    color:
                        isDark ? AppColors.darkBorder : AppColors.borderLight,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  borderSide: BorderSide(
                    color:
                        isDark ? AppColors.tealBright : AppColors.tealPrimary,
                    width: 1.8,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md + 2),
          if (services.isEmpty)
            DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(AppRadii.lg),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.borderLight,
                ),
              ),
              child: EmptyStateView(
                icon: Icons.search_off_rounded,
                title: 'No services found',
                message: 'Try another keyword or clear your search.',
                actionLabel: 'Clear Search',
                onAction: () {
                  _searchController.clear();
                  setState(() {});
                },
              ),
            )
          else
            for (int i = 0; i < services.length; i++) ...[
              ServiceListCard(
                service: services[i],
                collectedCount:
                    widget.checklistService.collectedCountFor(services[i].id),
                isFavorite: widget.favoritesService.isFavorite(services[i].id),
                onToggleFavorite: () => _toggleFavorite(services[i]),
                onTap: () => _openServiceDetails(services[i]),
              ),
              if (i != services.length - 1) const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
