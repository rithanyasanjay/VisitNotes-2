import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_routes.dart';
import 'services/guide_progress_service.dart';
import 'services/visit_notes_service.dart';

class VisitNotesApp extends StatefulWidget {
  const VisitNotesApp({super.key});

  @override
  State<VisitNotesApp> createState() => _VisitNotesAppState();
}

class _VisitNotesAppState extends State<VisitNotesApp> {
  final VisitNotesService _notesService = VisitNotesService();
  final GuideProgressService _guideProgressService = GuideProgressService();
  bool _isDarkMode = false;

  @override
  void dispose() {
    _notesService.dispose();
    _guideProgressService.dispose();
    super.dispose();
  }

  void _handleThemeChanged(bool isDark) {
    setState(() => _isDarkMode = isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      initialRoute: AppRoutes.home,
      onGenerateRoute: (settings) => AppRoutes.onGenerateRoute(
        settings,
        notesService: _notesService,
        guideProgress: _guideProgressService,
        isDarkMode: _isDarkMode,
        onThemeChanged: _handleThemeChanged,
      ),
    );
  }
}
