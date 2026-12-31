import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../models/visit_note.dart';
import '../../services/visit_notes_service.dart';

class CreateNoteScreen extends StatefulWidget {
  const CreateNoteScreen({
    super.key,
    required this.notesService,
  });

  final VisitNotesService notesService;

  @override
  State<CreateNoteScreen> createState() => _CreateNoteScreenState();
}

class _CreateNoteScreenState extends State<CreateNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _clientController = TextEditingController();
  final _locationController = TextEditingController();
  final _summaryController = TextEditingController();
  final _actionItemsController = TextEditingController();

  static const _categories = [
    'Client Visit',
    'Inspection',
    'Maintenance',
    'Review',
    'Follow-up',
  ];

  String _selectedCategory = _categories.first;
  VisitStatus _selectedStatus = VisitStatus.pending;
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _titleController.dispose();
    _clientController.dispose();
    _locationController.dispose();
    _summaryController.dispose();
    _actionItemsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _saveNote() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final actionItems = _actionItemsController.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    final created = widget.notesService.addNote(
      title: _titleController.text,
      clientName: _clientController.text,
      location: _locationController.text,
      category: _selectedCategory,
      visitDate: _selectedDate,
      summary: _summaryController.text,
      status: _selectedStatus,
      actionItems: actionItems,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Visit note saved.')),
    );
    Navigator.of(context).pop(created);
  }

  @override
  Widget build(BuildContext context) {
    final dateText =
        '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Visit Note'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Visit Title',
                hintText: 'e.g., Quarterly Site Inspection',
              ),
              textInputAction: TextInputAction.next,
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Please enter a visit title'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _clientController,
              decoration: const InputDecoration(
                labelText: 'Client / Organization',
                hintText: 'e.g., Harborview Logistics',
              ),
              textInputAction: TextInputAction.next,
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Please enter a client or organization name'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Location',
                hintText: 'e.g., Warehouse B, Dock 4',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              textInputAction: TextInputAction.next,
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Please enter a location'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(labelText: 'Category'),
              items: _categories
                  .map(
                    (category) => DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCategory = value);
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<VisitStatus>(
              initialValue: _selectedStatus,
              decoration: const InputDecoration(labelText: 'Status'),
              items: VisitStatus.values
                  .map(
                    (status) => DropdownMenuItem(
                      value: status,
                      child: Text(status.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedStatus = value);
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('Visit Date: $dateText'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _summaryController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Visit Summary',
                hintText: 'Record key observations, decisions, and outcomes...',
                alignLabelWithHint: true,
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Please add a short summary'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _actionItemsController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Action Items (Optional)',
                hintText: 'One item per line',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: _saveNote,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save Visit Note'),
            ),
          ],
        ),
      ),
    );
  }
}
