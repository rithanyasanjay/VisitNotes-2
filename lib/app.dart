import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/localization/app_localizations.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_routes.dart';
import 'services/accessibility_service.dart';
import 'services/appointments_service.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'services/document_checklist_service.dart';
import 'services/favorites_service.dart';
import 'services/guide_progress_service.dart';
import 'services/notifications_service.dart';
import 'services/visit_notes_service.dart';

class VisitNotesApp extends StatefulWidget {
  const VisitNotesApp({
    super.key,
    this.showSplash = false,
  });

  final bool showSplash;

  @override
  State<VisitNotesApp> createState() => _VisitNotesAppState();
}

class _VisitNotesAppState extends State<VisitNotesApp> {
  final VisitNotesService _notesService = VisitNotesService();
  final GuideProgressService _guideProgressService = GuideProgressService();
  final DocumentChecklistService _checklistService = DocumentChecklistService();
  final FavoritesService _favoritesService = FavoritesService();
  final AppointmentsService _appointmentsService = AppointmentsService();
  final NotificationsService _notificationsService = NotificationsService();
  final LocalizationService _localizationService = LocalizationService();
  final AccessibilityService _accessibilityService = AccessibilityService();
  final AuthService _authService = AuthService();
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _accessibilityService.load();
    _localizationService.load();
    _checklistService.load();
    _loadDatabase();
  }

  Future<void> _loadDatabase() async {
    await AppDatabase.instance.initialize();
    await Future.wait([
      _authService.load(),
      _favoritesService.load(),
      _notesService.load(),
      _appointmentsService.load(),
      _notificationsService.load(),
    ]);
  }

  @override
  void dispose() {
    _accessibilityService.dispose();
    _localizationService.dispose();
    _notesService.dispose();
    _guideProgressService.dispose();
    _checklistService.dispose();
    _favoritesService.dispose();
    _appointmentsService.dispose();
    _notificationsService.dispose();
    _authService.dispose();
    super.dispose();
  }

  void _handleThemeChanged(bool isDark) {
    setState(() => _isDarkMode = isDark);
  }

  @override
  Widget build(BuildContext context) {
    return AccessibilityScope(
      service: _accessibilityService,
      child: LanguageScope(
        service: _localizationService,
        child: ListenableBuilder(
          listenable: _accessibilityService,
          builder: (context, _) {
            final a11y = _accessibilityService;
            return MaterialApp(
              title: AppConstants.appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.buildLight(
                largeButtons: a11y.largeButtons,
                boldText: a11y.boldText,
                highContrast: a11y.highContrast,
              ),
              darkTheme: AppTheme.buildDark(
                largeButtons: a11y.largeButtons,
                boldText: a11y.boldText,
                highContrast: a11y.highContrast,
              ),
              themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
              builder: (context, child) {
                final media = MediaQuery.of(context);
                return MediaQuery(
                  data: media.copyWith(
                    textScaler: TextScaler.linear(a11y.textScale),
                    boldText: a11y.boldText || media.boldText,
                  ),
                  child: child ?? const SizedBox.shrink(),
                );
              },
              initialRoute:
                  widget.showSplash ? AppRoutes.splash : AppRoutes.home,
              onGenerateRoute: (settings) => AppRoutes.onGenerateRoute(
                settings,
                notesService: _notesService,
                guideProgress: _guideProgressService,
                checklistService: _checklistService,
                favoritesService: _favoritesService,
                appointmentsService: _appointmentsService,
                notificationsService: _notificationsService,
                accessibilityService: _accessibilityService,
                authService: _authService,
                isDarkMode: _isDarkMode,
                onThemeChanged: _handleThemeChanged,
              ),
            );
          },
        ),
      ),
    );
  }
}
