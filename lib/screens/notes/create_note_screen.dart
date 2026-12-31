import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../models/government_service.dart';
import '../../models/visit_note.dart';
import '../../services/visit_notes_service.dart';

class CreateNoteScreen extends StatefulWidget {
  const CreateNoteScreen({
    super.key,
    required this.notesService,
    this.prefillService,
    this.existingNote,
  });

  final VisitNotesService notesService;
  final GovernmentService? prefillService;
  final VisitNote? existingNote;

  @override
  State<CreateNoteScreen> createState() => _CreateNoteScreenState();
}

class _CreateNoteScreenState extends State<CreateNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _clientController = TextEditingController();
  final _locationController = TextEditingController();
  final _purposeController = TextEditingController();
  final _documentInputController = TextEditingController();
  final _additionalNotesController = TextEditingController();

  static const _categories = [
    'Aadhaar',
    'PAN',
    'Certificates',
    'Ration Card',
    'Passport',
    'Education',
    'Employment',
    'Welfare Schemes',
    'Client Visit',
    'Inspection',
    'Maintenance',
    'Review',
    'Follow-up',
  ];

  String _selectedCategory = _categories.first;
  VisitStatus _selectedStatus = VisitStatus.pending;
  DateTime _selectedDate = DateTime.now();
  final List<String> _requiredDocuments = [];

  bool get _isEditing => widget.existingNote != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingNote;
    final service = widget.prefillService;

    if (existing != null) {
      _titleController.text = existing.title;
      _clientController.text = existing.clientName;
      _locationController.text = existing.location;
      _purposeController.text = existing.summary;
      _additionalNotesController.text = existing.additionalNotes;
      _selectedDate = existing.visitDate;
      _selectedStatus = existing.status;
      _requiredDocuments.addAll(existing.actionItems);
      _selectedCategory = _categories.contains(existing.category)
          ? existing.category
          : _categories.first;
    } else if (service != null) {
      _titleController.text = service.title;
      _clientController.text = service.department;
      _locationController.text = service.officeLocation;
      _purposeController.text = service.description;
      _requiredDocuments.addAll(service.requiredDocuments);
      if (_categories.contains(service.categoryLabel)) {
        _selectedCategory = service.categoryLabel;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _clientController.dispose();
    _locationController.dispose();
    _purposeController.dispose();
    _documentInputController.dispose();
    _additionalNotesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (!mounted) return;
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _addDocumentItem() {
    final text = _documentInputController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _requiredDocuments.add(text);
      _documentInputController.clear();
    });
  }

  void _removeDocumentItem(int index) {
    setState(() => _requiredDocuments.removeAt(index));
  }

  void _confirmDelete() {
    final existing = widget.existingNote;
    if (existing == null) return;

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
          'Remove "${existing.title}" from your visit notes? This cannot be undone.',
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
              widget.notesService.deleteNote(existing.id);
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

  void _saveNote() {
    // Capture any pending typed document before validating/saving.
    final pendingDoc = _documentInputController.text.trim();
    if (pendingDoc.isNotEmpty) {
      _requiredDocuments.add(pendingDoc);
      _documentInputController.clear();
    }

    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_isEditing) {
      final updated = widget.notesService.updateNote(
        id: widget.existingNote!.id,
        title: _titleController.text,
        clientName: _clientController.text,
        location: _locationController.text,
        category: _selectedCategory,
        visitDate: _selectedDate,
        summary: _purposeController.text,
        status: _selectedStatus,
        actionItems: List<String>.from(_requiredDocuments),
        additionalNotes: _additionalNotesController.text,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Visit note updated.')),
      );
      Navigator.of(context).pop(updated);
    } else {
      final created = widget.notesService.addNote(
        title: _titleController.text,
        clientName: _clientController.text,
        location: _locationController.text,
        category: _selectedCategory,
        visitDate: _selectedDate,
        summary: _purposeController.text,
        status: _selectedStatus,
        actionItems: List<String>.from(_requiredDocuments),
        additionalNotes: _additionalNotesController.text,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Visit note saved.')),
      );
      Navigator.of(context).pop(created);
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing
              ? context.l10n.editVisitNoteTitle
              : context.l10n.newVisitNoteTitle,
        ),
        actions: [
          if (_isEditing)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: IconButton(
                tooltip: 'Delete note',
                onPressed: _confirmDelete,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          children: [
            _FormSectionCard(
              icon: Icons.edit_note_rounded,
              title: context.l10n.officeVisitDetails,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: context.l10n.visitTitleLabel,
                    hintText: 'e.g., Aadhaar Address Update',
                    prefixIcon: const Icon(Icons.title_rounded),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Please enter a visit title'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _clientController,
                  decoration: InputDecoration(
                    labelText: context.l10n.deptOfficeLabel,
                    hintText: 'e.g., Aadhaar Seva Kendra',
                    prefixIcon: const Icon(Icons.account_balance_rounded),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Please enter the department or office name'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _locationController,
                  decoration: InputDecoration(
                    labelText: context.l10n.officeCounterLabel,
                    hintText: 'e.g., Ground Floor, Counter 1',
                    prefixIcon: const Icon(Icons.location_on_rounded),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Please enter the office address or counter'
                      : null,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _FormSectionCard(
              icon: Icons.tune_rounded,
              title: context.l10n.visitDateAndStatus,
              children: [
                Material(
                  color: isDark
                      ? AppColors.darkSurfaceHigh
                      : AppColors.offWhiteCanvas,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  child: InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.borderLight,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 20,
                            color: isDark
                                ? AppColors.tealBright
                                : AppColors.tealPrimary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.l10n.officeVisitDate,
                                  style: textTheme.labelSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formatDate(_selectedDate),
                                  style: textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.edit_calendar_rounded,
                            size: 20,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: InputDecoration(
                    labelText: context.l10n.serviceCategoryLabel,
                    prefixIcon: const Icon(Icons.label_rounded),
                  ),
                  items: _categories
                      .map(
                        (category) => DropdownMenuItem(
                          value: category,
                          child: Text(context.l10n.categoryName(category)),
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
                  decoration: InputDecoration(
                    labelText: context.l10n.visitStatusLabel,
                    prefixIcon: const Icon(Icons.flag_rounded),
                  ),
                  items: VisitStatus.values
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(context.l10n.statusLabel(status.name)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedStatus = value);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _FormSectionCard(
              icon: Icons.assignment_rounded,
              title: context.l10n.purposeOfVisit,
              children: [
                TextFormField(
                  controller: _purposeController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: context.l10n.purposeLabel,
                    hintText:
                        'Describe why you are visiting this office (e.g., address update, renewal, verification)...',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Please enter the purpose of your visit'
                      : null,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _FormSectionCard(
              icon: Icons.checklist_rounded,
              title: context.l10n.requiredDocuments,
              trailing: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color:
                      isDark ? AppColors.darkSurfaceHigh : AppColors.tealSoft,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  '${_requiredDocuments.length}',
                  style: textTheme.labelSmall?.copyWith(
                    color: isDark ? AppColors.tealBright : AppColors.tealDark,
                  ),
                ),
              ),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _documentInputController,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _addDocumentItem(),
                        decoration: const InputDecoration(
                          hintText: 'Add a required document...',
                          prefixIcon: Icon(Icons.description_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _addDocumentItem,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(52, 52),
                        padding: EdgeInsets.zero,
                        backgroundColor: isDark
                            ? AppColors.tealBright
                            : AppColors.tealPrimary,
                        foregroundColor: isDark
                            ? AppColors.navyDeep
                            : AppColors.pureWhite,
                      ),
                      child: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
                if (_requiredDocuments.isEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'No documents added yet. Add ID proofs, forms, or receipts needed for this visit.',
                    style: textTheme.bodySmall,
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  for (int i = 0; i < _requiredDocuments.length; i++) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceHigh
                            : AppColors.offWhiteCanvas,
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.borderLight,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.description_rounded,
                            size: 18,
                            color: isDark
                                ? AppColors.tealBright
                                : AppColors.tealPrimary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _requiredDocuments[i],
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove document',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _removeDocumentItem(i),
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (i != _requiredDocuments.length - 1)
                      const SizedBox(height: 8),
                  ],
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _FormSectionCard(
              icon: Icons.sticky_note_2_rounded,
              title: context.l10n.additionalNotes,
              children: [
                TextFormField(
                  controller: _additionalNotesController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Additional Notes (Optional)',
                    hintText:
                        'Add token number, officer name, fee reminders, or follow-up instructions...',
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: _saveNote,
              style: FilledButton.styleFrom(
                backgroundColor:
                    isDark ? AppColors.tealBright : AppColors.tealPrimary,
                foregroundColor:
                    isDark ? AppColors.navyDeep : AppColors.pureWhite,
              ),
              icon: const Icon(Icons.save_rounded),
              label: Text(
                _isEditing
                    ? context.l10n.updateVisitNote
                    : context.l10n.saveVisitNote,
              ),
            ),
            if (_isEditing) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(
                    color: AppColors.error.withValues(alpha: 0.35),
                  ),
                ),
                onPressed: _confirmDelete,
                icon: const Icon(Icons.delete_outline_rounded, size: 19),
                label: Text(context.l10n.deleteVisitNote),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
    required this.icon,
    required this.title,
    required this.children,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.borderLight,
        ),
        boxShadow: AppShadows.softCard(isDark: isDark),
      ),
      child: Padding(
        padding: AppSpacing.cardPaddingLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color:
                        isDark ? AppColors.darkSurfaceHigh : AppColors.tealSoft,
                    borderRadius: BorderRadius.circular(AppRadii.xs),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: isDark ? AppColors.tealBright : AppColors.tealDark,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: textTheme.titleMedium)),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ...children,
          ],
        ),
      ),
    );
  }
}
