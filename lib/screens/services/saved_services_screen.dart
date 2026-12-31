import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../models/government_service.dart';
import '../../routes/app_routes.dart';
import '../../services/document_checklist_service.dart';
import '../../services/favorites_service.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/service_list_card.dart';

class SavedServicesScreen extends StatelessWidget {
  const SavedServicesScreen({
    super.key,
    required this.favoritesService,
    required this.checklistService,
  });

  final FavoritesService favoritesService;
  final DocumentChecklistService checklistService;

  void _openServiceDetails(BuildContext context, GovernmentService service) {
    Navigator.of(context).pushNamed(
      AppRoutes.serviceDetail,
      arguments: service,
    );
  }

  void _openSearch(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.searchServices);
  }

  void _removeService(BuildContext context, GovernmentService service) {
    favoritesService.removeFavorite(service.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${service.title}" from saved services.'),
          action: SnackBarAction(
            label: 'Undo',
            textColor: AppColors.tealBright,
            onPressed: () => favoritesService.addFavorite(service.id),
          ),
        ),
      );
  }

  void _confirmClearAll(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: AppColors.errorContainer,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.delete_sweep_rounded,
            color: AppColors.error,
          ),
        ),
        title: const Text('Clear all saved services?'),
        content: const Text(
          'This removes every service from your favourites list. Your document checklists will stay saved.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.pureWhite,
            ),
            onPressed: () {
              favoritesService.clearAll();
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cleared all saved services.')),
              );
            },
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Services'),
        actions: [
          ListenableBuilder(
            listenable: favoritesService,
            builder: (context, _) {
              if (favoritesService.count == 0) {
                return const SizedBox.shrink();
              }
              return TextButton(
                onPressed: () => _confirmClearAll(context),
                child: const Text('Clear all'),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([favoritesService, checklistService]),
        builder: (context, _) {
          final saved = favoritesService.savedServices;

          if (saved.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    border: Border.all(
                      color:
                          isDark ? AppColors.darkBorder : AppColors.borderLight,
                    ),
                    boxShadow: AppShadows.softCard(isDark: isDark),
                  ),
                  child: EmptyStateView(
                    icon: Icons.favorite_border_rounded,
                    title: 'No saved services yet',
                    message:
                        'Tap the heart icon on any government service card to bookmark it here for quick access.',
                    actionLabel: 'Browse Services',
                    onAction: () => _openSearch(context),
                  ),
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xl,
            ),
            children: [
              // Summary Hero Banner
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
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color:
                                  AppColors.pureWhite.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(AppRadii.md),
                            ),
                            child: const Icon(
                              Icons.favorite_rounded,
                              color: AppColors.tealContainer,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${saved.length} saved ${saved.length == 1 ? 'service' : 'services'}',
                                  style: const TextStyle(
                                    color: AppColors.pureWhite,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Tap the heart icon anytime to remove a service',
                                  style: TextStyle(
                                    color: AppColors.pureWhite
                                        .withValues(alpha: 0.84),
                                    fontSize: 13,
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
              const SizedBox(height: AppSpacing.md + 2),
              for (int i = 0; i < saved.length; i++) ...[
                ServiceListCard(
                  service: saved[i],
                  collectedCount:
                      checklistService.collectedCountFor(saved[i].id),
                  isFavorite: true,
                  onToggleFavorite: () => _removeService(context, saved[i]),
                  onTap: () => _openServiceDetails(context, saved[i]),
                ),
                if (i != saved.length - 1) const SizedBox(height: 12),
              ],
            ],
          );
        },
      ),
    );
  }
}
