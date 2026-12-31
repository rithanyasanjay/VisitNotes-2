import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../models/government_service.dart';
import '../../routes/app_routes.dart';
import '../../services/document_checklist_service.dart';
import '../../services/favorites_service.dart';
import '../../services/government_services_data.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/section_header.dart';
import '../../widgets/service_list_card.dart';

class SearchServicesScreen extends StatefulWidget {
  const SearchServicesScreen({
    super.key,
    required this.checklistService,
    required this.favoritesService,
    this.initialQuery = '',
    this.initialCategoryId,
  });

  final DocumentChecklistService checklistService;
  final FavoritesService favoritesService;
  final String initialQuery;
  final String? initialCategoryId;

  @override
  State<SearchServicesScreen> createState() => _SearchServicesScreenState();
}

class _SearchServicesScreenState extends State<SearchServicesScreen> {
  static final List<String> _recentSearches = [];

  late final TextEditingController _searchController;
  late final Listenable _mergedServiceState;
  final FocusNode _focusNode = FocusNode();

  String? _selectedCategoryId;
  bool _popularOnly = false;
  ServiceDurationFilter _durationFilter = ServiceDurationFilter.any;
  ServiceSortOption _sortBy = ServiceSortOption.relevance;
  late List<String> _cachedSuggestions;
  late List<GovernmentService> _cachedResults;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    _mergedServiceState = Listenable.merge([
      widget.checklistService,
      widget.favoritesService,
    ]);
    _selectedCategoryId = widget.initialCategoryId;
    _recomputeResults();
  }

  void _recomputeResults() {
    final query = _searchController.text;
    _cachedSuggestions = GovernmentServicesData.suggestionsFor(query);
    _cachedResults = GovernmentServicesData.filter(
      query: query,
      categoryId: _selectedCategoryId,
      popularOnly: _popularOnly,
      duration: _durationFilter,
      sortBy: _sortBy,
    );
  }

  void _updateSearchState(VoidCallback fn) {
    setState(() {
      fn();
      _recomputeResults();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  int get _activeAdvancedFilterCount {
    var count = 0;
    if (_popularOnly) count++;
    if (_durationFilter != ServiceDurationFilter.any) count++;
    if (_sortBy != ServiceSortOption.relevance) count++;
    return count;
  }

  bool get _hasAnyQueryOrFilter =>
      _searchController.text.trim().isNotEmpty ||
      _selectedCategoryId != null ||
      _activeAdvancedFilterCount > 0;

  void _recordSearch(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return;
    _recentSearches.removeWhere(
      (item) => item.toLowerCase() == trimmed.toLowerCase(),
    );
    _recentSearches.insert(0, trimmed);
    if (_recentSearches.length > 6) {
      _recentSearches.removeLast();
    }
  }

  void _applySuggestion(String value) {
    _searchController.text = value;
    _searchController.selection = TextSelection.collapsed(offset: value.length);
    _recordSearch(value);
    _focusNode.unfocus();
    _updateSearchState(() {});
  }

  void _clearAllFilters() {
    _updateSearchState(() {
      _searchController.clear();
      _selectedCategoryId = null;
      _popularOnly = false;
      _durationFilter = ServiceDurationFilter.any;
      _sortBy = ServiceSortOption.relevance;
    });
  }

  void _openServiceDetails(GovernmentService service) {
    _recordSearch(_searchController.text);
    Navigator.of(context).pushNamed(
      AppRoutes.serviceDetail,
      arguments: service,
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

  void _openFilterSheet() {
    var draftPopular = _popularOnly;
    var draftDuration = _durationFilter;
    var draftSort = _sortBy;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
        final colorScheme = Theme.of(sheetContext).colorScheme;
        final textTheme = Theme.of(sheetContext).textTheme;

        return StatefulBuilder(
          builder: (context, setSheetState) {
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
                            color: isDark
                                ? AppColors.darkBorder
                                : AppColors.borderLight,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md + 4),
                      Row(
                        children: [
                          Text(
                            context.l10n.filterAndSort,
                            style: textTheme.titleLarge,
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              setSheetState(() {
                                draftPopular = false;
                                draftDuration = ServiceDurationFilter.any;
                                draftSort = ServiceSortOption.relevance;
                              });
                            },
                            child: Text(context.l10n.reset),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        context.l10n.estimatedVisitTime,
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final option in ServiceDurationFilter.values)
                            ChoiceChip(
                              label: Text(option.label),
                              selected: draftDuration == option,
                              showCheckmark: false,
                              onSelected: (_) =>
                                  setSheetState(() => draftDuration = option),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md + 2),
                      Text(
                        context.l10n.sortResultsBy,
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final option in ServiceSortOption.values)
                            ChoiceChip(
                              label: Text(option.label),
                              selected: draftSort == option,
                              showCheckmark: false,
                              onSelected: (_) =>
                                  setSheetState(() => draftSort = option),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceHigh
                              : AppColors.offWhiteCanvas,
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkBorder
                                : AppColors.borderLight,
                          ),
                        ),
                        child: SwitchListTile(
                          secondary: Icon(
                            Icons.local_fire_department_rounded,
                            color: isDark
                                ? AppColors.tealBright
                                : AppColors.tealPrimary,
                          ),
                          title: Text(
                            context.l10n.popularOnly,
                            style: textTheme.titleSmall,
                          ),
                          subtitle: Text(
                            context.l10n.popularOnlySub,
                            style: textTheme.bodySmall,
                          ),
                          value: draftPopular,
                          onChanged: (value) =>
                              setSheetState(() => draftPopular = value),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () {
                            _updateSearchState(() {
                              _popularOnly = draftPopular;
                              _durationFilter = draftDuration;
                              _sortBy = draftSort;
                            });
                            Navigator.of(sheetContext).pop();
                          },
                          icon: const Icon(Icons.check_rounded),
                          label: Text(context.l10n.applyFilters),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final query = _searchController.text;
    final suggestions = _cachedSuggestions;
    final results = _cachedResults;

    final activeCount = _activeAdvancedFilterCount;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.searchServicesTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: IconButton(
              tooltip: 'Filter & sort',
              onPressed: _openFilterSheet,
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: activeCount > 0
                          ? (isDark
                              ? AppColors.tealBright
                              : AppColors.navyPrimary)
                          : (isDark
                              ? AppColors.darkSurfaceHigh
                              : AppColors.tealSoft),
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    child: Icon(
                      Icons.tune_rounded,
                      size: 20,
                      color: activeCount > 0
                          ? (isDark ? AppColors.navyDeep : AppColors.pureWhite)
                          : (isDark
                              ? AppColors.tealBright
                              : AppColors.tealDark),
                    ),
                  ),
                  if (activeCount > 0)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: const BoxDecoration(
                          color: AppColors.tealPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '$activeCount',
                            style: const TextStyle(
                              color: AppColors.pureWhite,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar & Category Chips Header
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
                  focusNode: _focusNode,
                  autofocus: widget.initialQuery.isEmpty &&
                      widget.initialCategoryId == null,
                  textInputAction: TextInputAction.search,
                  onChanged: (_) => _updateSearchState(() {}),
                  onSubmitted: (value) {
                    _recordSearch(value);
                    _updateSearchState(() {});
                  },
                  decoration: InputDecoration(
                    hintText: context.l10n.searchServicesHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              _updateSearchState(() {});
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
                            _updateSearchState(() => _selectedCategoryId = null),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      for (final category
                          in GovernmentServicesData.categories) ...[
                        FilterChip(
                          avatar: Icon(
                            category.icon,
                            size: 16,
                            color: _selectedCategoryId == category.id
                                ? (isDark
                                    ? AppColors.navyDeep
                                    : AppColors.pureWhite)
                                : (isDark
                                    ? AppColors.tealBright
                                    : category.accentColor),
                          ),
                          label: Text(context.l10n.categoryName(category.name)),
                          selected: _selectedCategoryId == category.id,
                          showCheckmark: false,
                          onSelected: (selected) {
                            _updateSearchState(() {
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
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xl,
              ),
              children: [
                // Active Advanced Filter Pills
                if (_activeAdvancedFilterCount > 0) ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (_popularOnly)
                        InputChip(
                          avatar: const Icon(
                            Icons.local_fire_department_rounded,
                            size: 15,
                          ),
                          label: const Text('Popular only'),
                          onDeleted: () =>
                              _updateSearchState(() => _popularOnly = false),
                        ),
                      if (_durationFilter != ServiceDurationFilter.any)
                        InputChip(
                          avatar: const Icon(Icons.schedule_rounded, size: 15),
                          label: Text(_durationFilter.label),
                          onDeleted: () => _updateSearchState(
                            () => _durationFilter = ServiceDurationFilter.any,
                          ),
                        ),
                      if (_sortBy != ServiceSortOption.relevance)
                        InputChip(
                          avatar: const Icon(Icons.sort_rounded, size: 15),
                          label: Text(_sortBy.label),
                          onDeleted: () => _updateSearchState(
                            () => _sortBy = ServiceSortOption.relevance,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                // Suggestions Block (when browsing empty search)
                if (!_hasAnyQueryOrFilter) ...[
                  if (_recentSearches.isNotEmpty) ...[
                    SectionHeader(
                      title: context.l10n.recentSearches,
                      actionLabel: context.l10n.clearAll,
                      onAction: () => setState(_recentSearches.clear),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final item in _recentSearches)
                          InputChip(
                            avatar: const Icon(
                              Icons.history_rounded,
                              size: 16,
                            ),
                            label: Text(item),
                            onPressed: () => _applySuggestion(item),
                            onDeleted: () => setState(
                              () => _recentSearches.remove(item),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  SectionHeader(
                    title: context.l10n.searchSuggestions,
                    subtitle: context.l10n.searchSuggestionsSub,
                  ),
                  const SizedBox(height: AppSpacing.sm + 2),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final term
                          in GovernmentServicesData.popularSearches)
                        ActionChip(
                          avatar: Icon(
                            Icons.trending_up_rounded,
                            size: 16,
                            color: isDark
                                ? AppColors.tealBright
                                : AppColors.tealPrimary,
                          ),
                          label: Text(term),
                          onPressed: () => _applySuggestion(term),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                // Instant Autocomplete Suggestion Strip while typing
                if (query.trim().isNotEmpty &&
                    suggestions.isNotEmpty &&
                    results.length != 1) ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final suggestion in suggestions.take(4))
                        if (suggestion.toLowerCase() !=
                            query.trim().toLowerCase())
                          ActionChip(
                            avatar: const Icon(
                              Icons.north_west_rounded,
                              size: 14,
                            ),
                            label: Text(suggestion),
                            onPressed: () => _applySuggestion(suggestion),
                          ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                // Results Header
                SectionHeader(
                  title: _hasAnyQueryOrFilter
                      ? context.l10n.searchResults
                      : context.l10n.allGovServices,
                  subtitle: context.l10n.servicesFound(results.length),
                  actionLabel:
                      _hasAnyQueryOrFilter ? context.l10n.clearAll : null,
                  onAction: _hasAnyQueryOrFilter ? _clearAllFilters : null,
                ),
                const SizedBox(height: AppSpacing.sm + 4),
                // Results List or No-Results Message
                if (results.isEmpty) ...[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.borderLight,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Column(
                        children: [
                          EmptyStateView(
                            icon: Icons.search_off_rounded,
                            title: context.l10n.noMatchingServices,
                            message: query.trim().isNotEmpty
                                ? (context.l10n.isTamil
                                    ? '"${query.trim()}" க்கான அரசு சேவைகள் கிடைக்கவில்லை.'
                                    : 'We could not find any government services '
                                        'for "${query.trim()}" with your current filters.')
                                : context.l10n.noMatchingServicesSub,
                            actionLabel: context.l10n.clearFilters,
                            onAction: _clearAllFilters,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  context.l10n.trySearchingFor,
                                  style: textTheme.labelMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (final term in GovernmentServicesData
                                        .popularSearches
                                        .take(4))
                                      ActionChip(
                                        label: Text(term),
                                        onPressed: () {
                                          _selectedCategoryId = null;
                                          _popularOnly = false;
                                          _durationFilter =
                                              ServiceDurationFilter.any;
                                          _applySuggestion(term);
                                        },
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
                ] else
                  ListenableBuilder(
                    listenable: _mergedServiceState,
                    builder: (context, _) => Column(
                      children: [
                        for (int i = 0; i < results.length; i++) ...[
                          ServiceListCard(
                            service: results[i],
                            collectedCount: widget.checklistService
                                .collectedCountFor(results[i].id),
                            isFavorite: widget.favoritesService
                                .isFavorite(results[i].id),
                            onToggleFavorite: () => _toggleFavorite(results[i]),
                            onTap: () => _openServiceDetails(results[i]),
                          ),
                          if (i != results.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
