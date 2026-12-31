import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../services/visit_notes_service.dart';
import 'home/home_screen.dart';
import 'notes/notes_list_screen.dart';
import 'schedule/schedule_screen.dart';
import 'settings/settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.notesService,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  final VisitNotesService notesService;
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

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      HomeScreen(
        notesService: widget.notesService,
        onNewNote: _openCreateNote,
        onViewAllNotes: () => _selectTab(1),
      ),
      NotesListScreen(
        notesService: widget.notesService,
        onNewNote: _openCreateNote,
      ),
      ScheduleScreen(
        notesService: widget.notesService,
        onNewNote: _openCreateNote,
      ),
      SettingsScreen(
        notesService: widget.notesService,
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
          : FloatingActionButton.extended(
              onPressed: _openCreateNote,
              icon: const Icon(Icons.add),
              label: const Text('New Note'),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.notes_outlined),
            selectedIcon: Icon(Icons.notes),
            label: 'Notes',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Schedule',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
