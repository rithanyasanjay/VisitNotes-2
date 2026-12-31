import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../models/visit_note.dart';
import '../../routes/app_routes.dart';
import '../../services/visit_notes_service.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/visit_note_card.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({
    super.key,
    required this.notesService,
    required this.onNewNote,
  });

  final VisitNotesService notesService;
  final VoidCallback onNewNote;

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  final TextEditingController _searchController = TextEditingController();
  VisitStatus? _selectedStatus;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visit Notes'),
      ),
      body: ListenableBuilder(
        listenable: widget.notesService,
        builder: (context, _) {
          final filteredNotes = widget.notesService.filterNotes(
            query: _searchController.text,
            status: _selectedStatus,
          );

          return Column(
            children: [
              Container(
                color: Theme.of(context).colorScheme.surface,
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
                        hintText: 'Search title, client, or location',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                              ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm + 4),
                    SizedBox(
                      height: 38,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          FilterChip(
                            label: const Text('All'),
                            selected: _selectedStatus == null,
                            onSelected: (_) =>
                                setState(() => _selectedStatus = null),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          for (final status in VisitStatus.values) ...[
                            FilterChip(
                              label: Text(status.label),
                              selected: _selectedStatus == status,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedStatus = selected ? status : null;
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
                child: filteredNotes.isEmpty
                    ? EmptyStateView(
                        icon: Icons.search_off_outlined,
                        title: 'No matching notes',
                        message: 'Try another search term or add a new visit note.',
                        actionLabel: 'Create Note',
                        onAction: widget.onNewNote,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.md,
                          AppSpacing.md,
                          96,
                        ),
                        itemCount: filteredNotes.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm + 4),
                        itemBuilder: (context, index) {
                          final note = filteredNotes[index];
                          return VisitNoteCard(
                            note: note,
                            onTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.noteDetail,
                              arguments: note,
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
