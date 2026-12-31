import 'package:material_ui/material_ui.dart';

import '../core/localization/app_localizations.dart';
import '../core/theme/app_colors.dart';
import '../routes/app_routes.dart';
import '../services/accessibility_service.dart';
import '../services/appointments_service.dart';
import '../services/auth_service.dart';
import '../services/document_checklist_service.dart';
import '../services/favorites_service.dart';
import '../services/notifications_service.dart';
import '../services/visit_notes_service.dart';
import 'home/home_screen.dart';
import 'notes/notes_list_screen.dart';
import 'schedule/schedule_screen.dart';
import 'settings/settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.notesService,
    required this.checklistService,
    required this.favoritesService,
    required this.appointmentsService,
    required this.notificationsService,
    required this.authService,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  final VisitNotesService notesService;
  final DocumentChecklistService checklistService;
  final FavoritesService favoritesService;
  final AppointmentsService appointmentsService;
  final NotificationsService notificationsService;
  final AuthService authService;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void _openCreateNote() {
    Navigator.of(context).pushNamed(AppRoutes.createNote);
  }

  void _openNewAppointment() {
    Navigator.of(context).pushNamed(AppRoutes.appointmentForm);
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final largeButtons = context.accessibility.largeButtons;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screens = <Widget>[
      HomeScreen(
        notesService: widget.notesService,
        checklistService: widget.checklistService,
        favoritesService: widget.favoritesService,
        notificationsService: widget.notificationsService,
        onNewNote: _openCreateNote,
        onViewAllNotes: () => _selectTab(1),
        onViewSchedule: () => _selectTab(2),
      ),
      NotesListScreen(
        notesService: widget.notesService,
        onNewNote: _openCreateNote,
      ),
      ScheduleScreen(
        appointmentsService: widget.appointmentsService,
        onNewAppointment: _openNewAppointment,
      ),
      SettingsScreen(
        notesService: widget.notesService,
        checklistService: widget.checklistService,
        favoritesService: widget.favoritesService,
        notificationsService: widget.notificationsService,
        authService: widget.authService,
        isDarkMode: widget.isDarkMode,
        onThemeChanged: widget.onThemeChanged,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      floatingActionButton: _selectedIndex == 3
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.md),
                boxShadow: AppShadows.tealGlow(),
              ),
              child: FloatingActionButton.extended(
                onPressed: _selectedIndex == 2
                    ? _openNewAppointment
                    : _openCreateNote,
                elevation: 0,
                icon: Icon(
                  _selectedIndex == 2
                      ? Icons.event_available_rounded
                      : Icons.add_rounded,
                  size: largeButtons ? 26 : 22,
                ),
                label: Text(_selectedIndex == 2 ? l10n.newVisit : l10n.newNote),
              ),
            ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.borderLight,
              width: 1,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _selectTab,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: l10n.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.sticky_note_2_outlined),
              selectedIcon: const Icon(Icons.sticky_note_2_rounded),
              label: l10n.navNotes,
            ),
            NavigationDestination(
              icon: const Icon(Icons.calendar_month_outlined),
              selectedIcon: const Icon(Icons.calendar_month_rounded),
              label: l10n.navSchedule,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings_rounded),
              label: l10n.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
