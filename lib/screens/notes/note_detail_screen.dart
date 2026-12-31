import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../models/visit_note.dart';
import '../../services/visit_notes_service.dart';
import '../../widgets/empty_state_view.dart';

class NoteDetailScreen extends StatelessWidget {
  const NoteDetailScreen({
    super.key,
    required this.noteId,
    required this.notesService,
  });

  final String noteId;
  final VisitNotesService notesService;

  void _confirmDelete(BuildContext context, VisitNote note) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete visit note?'),
        content: Text('Remove "${note.title}" from your visit notes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.pureWhite,
            ),
            onPressed: () {
              notesService.deleteNote(note.id);
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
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
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: notesService,
      builder: (context, _) {
        final note = notesService.getById(noteId);

        if (note == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Visit Details')),
            body: const EmptyStateView(
              icon: Icons.description_outlined,
              title: 'Note not found',
              message: 'This visit note may have been deleted.',
            ),
          );
        }

        final isCompleted = note.status == VisitStatus.completed;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Visit Details'),
            actions: [
              IconButton(
                tooltip: 'Delete note',
                onPressed: () => _confirmDelete(context, note),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          Chip(
                            label: Text(note.category),
                            backgroundColor: colorScheme.primaryContainer,
                            side: BorderSide.none,
                          ),
                          Chip(
                            label: Text(note.status.label),
                            avatar: Icon(
                              isCompleted
                                  ? Icons.check_circle
                                  : Icons.schedule,
                              size: 16,
                              color: isCompleted
                                  ? AppColors.success
                                  : colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        note.title,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _MetaRow(
                        icon: Icons.business_outlined,
                        label: 'Client',
                        value: note.clientName,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _MetaRow(
                        icon: Icons.location_on_outlined,
                        label: 'Location',
                        value: note.location,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _MetaRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Date',
                        value: note.formattedDate,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Visit Summary',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        note.summary,
                        style: textTheme.bodyMedium?.copyWith(height: 1.55),
                      ),
                    ],
                  ),
                ),
              ),
              if (note.actionItems.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Action Items',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm + 4),
                        for (final item in note.actionItems) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.check_circle_outline,
                                size: 18,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  item,
                                  style: textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: () {
                  final nextStatus = isCompleted
                      ? VisitStatus.pending
                      : VisitStatus.completed;
                  notesService.updateStatus(note.id, nextStatus);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isCompleted
                            ? 'Marked as Pending.'
                            : 'Marked as Completed.',
                      ),
                    ),
                  );
                },
                icon: Icon(
                  isCompleted ? Icons.replay : Icons.check_circle_outline,
                ),
                label: Text(
                  isCompleted ? 'Reopen Visit Note' : 'Mark as Completed',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(icon, size: 18, color: colorScheme.primary),
        const SizedBox(width: AppSpacing.sm),
        Text(
          '$label: ',
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
