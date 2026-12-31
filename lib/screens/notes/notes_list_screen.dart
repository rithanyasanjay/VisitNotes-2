import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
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

  void _editNote(VisitNote note) {
    Navigator.of(context).pushNamed(
      AppRoutes.editNote,
      arguments: note,
    );
  }

  void _confirmDelete(VisitNote note) {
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
            Icons.delete_outline_rounded,
            color: AppColors.error,
          ),
        ),
        title: const Text('Delete visit note?'),
        content: Text(
          'Remove "${note.title}" from your visit notes? This cannot be undone.',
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
              widget.notesService.deleteNote(note.id);
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Visit note deleted.')),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.visitNotesTitle),
        actions: [
          ListenableBuilder(
            listenable: widget.notesService,
            builder: (context, _) {
              final count = widget.notesService.totalCount;
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceHigh
                          : AppColors.tealSoft,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Text(
                      '$count ${count == 1 ? 'note' : 'notes'}',
                      style: textTheme.labelSmall?.copyWith(
                        color: isDark
                            ? AppColors.tealBright
                            : AppColors.tealDark,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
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
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: context.l10n.searchNotesHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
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
                            selected: _selectedStatus == null,
                            showCheckmark: false,
                            onSelected: (_) =>
                                setState(() => _selectedStatus = null),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          for (final status in VisitStatus.values) ...[
                            FilterChip(
                              label: Text(
                                context.l10n.statusLabel(status.name),
                              ),
                              selected: _selectedStatus == status,
                              showCheckmark: false,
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
                        icon: Icons.search_off_rounded,
                        title: context.l10n.noMatchingNotes,
                        message: context.l10n.noVisitNotesYetSub,
                        actionLabel: context.l10n.createNote,
                        onAction: widget.onNewNote,
                      )
                    : ListView.separated(
                        padding: AppSpacing.screenPadding,
                        itemCount: filteredNotes.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final note = filteredNotes[index];
                          return VisitNoteCard(
                            note: note,
                            onTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.noteDetail,
                              arguments: note,
                            ),
                            onEdit: () => _editNote(note),
                            onDelete: () => _confirmDelete(note),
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
