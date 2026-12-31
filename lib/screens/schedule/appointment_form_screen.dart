import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../models/visit_appointment.dart';
import '../../services/appointments_service.dart';

class AppointmentFormScreen extends StatefulWidget {
  const AppointmentFormScreen({
    super.key,
    required this.appointmentsService,
    this.existingAppointment,
  });

  final AppointmentsService appointmentsService;
  final VisitAppointment? existingAppointment;

  @override
  State<AppointmentFormScreen> createState() => _AppointmentFormScreenState();
}

class _AppointmentFormScreenState extends State<AppointmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _officeController = TextEditingController();
  final _locationController = TextEditingController();
  final _purposeController = TextEditingController();
  final _notesController = TextEditingController();

  static const _categories = [
    'Aadhaar',
    'PAN',
    'Certificates',
    'Ration Card',
    'Passport',
    'Education',
    'Employment',
    'Welfare Schemes',
  ];

  late String _selectedCategory;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late bool _reminderEnabled;
  late ReminderOption _reminderOption;
  late bool _isCompleted;

  bool get _isEditing => widget.existingAppointment != null;

  DateTime get _combinedDateTime => DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

  @override
  void initState() {
    super.initState();
    final existing = widget.existingAppointment;
    if (existing != null) {
      _titleController.text = existing.title;
      _officeController.text = existing.officeName;
      _locationController.text = existing.location;
      _purposeController.text = existing.purpose;
      _notesController.text = existing.notes;
      _selectedCategory = _categories.contains(existing.category)
          ? existing.category
          : _categories.first;
      _selectedDate = DateTime(
        existing.dateTime.year,
        existing.dateTime.month,
        existing.dateTime.day,
      );
      _selectedTime = TimeOfDay(
        hour: existing.dateTime.hour,
        minute: existing.dateTime.minute,
      );
      _reminderEnabled = existing.reminderEnabled;
      _reminderOption = existing.reminderOption;
      _isCompleted = existing.isCompleted;
    } else {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      _selectedCategory = _categories.first;
      _selectedDate = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
      _selectedTime = const TimeOfDay(hour: 10, minute: 30);
      _reminderEnabled = true;
      _reminderOption = ReminderOption.min30;
      _isCompleted = false;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _officeController.dispose();
    _locationController.dispose();
    _purposeController.dispose();
    _notesController.dispose();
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

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (!mounted) return;
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _confirmDelete() {
    final existing = widget.existingAppointment;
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
        title: const Text('Delete appointment?'),
        content: Text(
          'Remove "${existing.title}" from your visit schedule?',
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
              widget.appointmentsService.deleteAppointment(existing.id);
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Appointment deleted.')),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_isEditing) {
      widget.appointmentsService.updateAppointment(
        id: widget.existingAppointment!.id,
        title: _titleController.text,
        officeName: _officeController.text,
        location: _locationController.text,
        category: _selectedCategory,
        dateTime: _combinedDateTime,
        purpose: _purposeController.text,
        reminderEnabled: _reminderEnabled,
        reminderOption: _reminderOption,
        isCompleted: _isCompleted,
        notes: _notesController.text,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _reminderEnabled
                ? 'Appointment updated • Alert ${_reminderOption.label}.'
                : 'Appointment updated.',
          ),
        ),
      );
    } else {
      widget.appointmentsService.addAppointment(
        title: _titleController.text,
        officeName: _officeController.text,
        location: _locationController.text,
        category: _selectedCategory,
        dateTime: _combinedDateTime,
        purpose: _purposeController.text,
        reminderEnabled: _reminderEnabled,
        reminderOption: _reminderOption,
        notes: _notesController.text,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _reminderEnabled
                ? 'Appointment scheduled • Alert ${_reminderOption.label}.'
                : 'Appointment scheduled.',
          ),
        ),
      );
    }
    Navigator.of(context).pop();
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

  String _formatTime(TimeOfDay time) {
    final dt = DateTime(2026, 1, 1, time.hour, time.minute);
    return VisitAppointment.formatTimeFromDateTime(dt);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final reminderTime = _combinedDateTime.subtract(_reminderOption.offset);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing
              ? context.l10n.editAppointmentTitle
              : context.l10n.scheduleVisitTitle,
        ),
        actions: [
          if (_isEditing)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: IconButton(
                tooltip: 'Delete appointment',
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
            _ScheduleSectionCard(
              icon: Icons.event_note_rounded,
              title: context.l10n.appointmentDetails,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Appointment Title',
                    hintText: 'e.g., Passport Renewal Slot',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Please enter an appointment title'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _officeController,
                  decoration: const InputDecoration(
                    labelText: 'Government Office',
                    hintText: 'e.g., Regional Passport Office',
                    prefixIcon: Icon(Icons.account_balance_rounded),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Please enter the office name'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Address / Counter',
                    hintText: 'e.g., Tower A, Counter 2',
                    prefixIcon: Icon(Icons.location_on_rounded),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Please enter the location or counter'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Service Category',
                    prefixIcon: Icon(Icons.label_rounded),
                  ),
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
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _ScheduleSectionCard(
              icon: Icons.calendar_month_rounded,
              title: context.l10n.dateAndTime,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _PickerTile(
                        icon: Icons.calendar_today_rounded,
                        label: context.l10n.visitDate,
                        value: _formatDate(_selectedDate),
                        onTap: _pickDate,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _PickerTile(
                        icon: Icons.access_time_rounded,
                        label: context.l10n.visitTime,
                        value: _formatTime(_selectedTime),
                        onTap: _pickTime,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _ScheduleSectionCard(
              icon: Icons.notifications_active_rounded,
              title: context.l10n.notificationReminder,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    context.l10n.enableReminderAlert,
                    style: textTheme.titleSmall,
                  ),
                  subtitle: Text(
                    _reminderEnabled
                        ? 'Alert scheduled for ${VisitAppointment.formatTimeFromDateTime(reminderTime)}'
                        : 'No reminder notification set',
                    style: textTheme.bodySmall,
                  ),
                  value: _reminderEnabled,
                  onChanged: (value) =>
                      setState(() => _reminderEnabled = value),
                ),
                if (_reminderEnabled) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final option in ReminderOption.values)
                        ChoiceChip(
                          label: Text(option.label),
                          selected: _reminderOption == option,
                          showCheckmark: false,
                          onSelected: (_) =>
                              setState(() => _reminderOption = option),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceHigh
                          : AppColors.tealSoft,
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.notifications_rounded,
                          size: 17,
                          color: isDark
                              ? AppColors.tealBright
                              : AppColors.tealDark,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'In-app reminder saved for ${_reminderOption.label} '
                            '(${_formatDate(reminderTime)}, ${VisitAppointment.formatTimeFromDateTime(reminderTime)}).',
                            style: textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? AppColors.pureWhite
                                  : AppColors.navyPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _ScheduleSectionCard(
              icon: Icons.assignment_rounded,
              title: context.l10n.purposeAndNotes,
              children: [
                TextFormField(
                  controller: _purposeController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Purpose of Visit',
                    hintText: 'What do you need to complete during this visit?',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Please enter the visit purpose'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Extra Notes (Optional)',
                    hintText: 'Token number, documents reminder, fee info...',
                    alignLabelWithHint: true,
                  ),
                ),
                if (_isEditing) ...[
                  const SizedBox(height: 10),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.tealPrimary,
                    title: Text(
                      'Mark visit as completed',
                      style: textTheme.titleSmall,
                    ),
                    value: _isCompleted,
                    onChanged: (value) =>
                        setState(() => _isCompleted = value ?? false),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor:
                    isDark ? AppColors.tealBright : AppColors.tealPrimary,
                foregroundColor:
                    isDark ? AppColors.navyDeep : AppColors.pureWhite,
              ),
              icon: const Icon(Icons.save_rounded),
              label: Text(
                _isEditing
                    ? context.l10n.updateAppointment
                    : context.l10n.saveAppointment,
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
                label: Text(context.l10n.deleteAppointment),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Note: Reminders are stored in-app on this device.',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: isDark ? AppColors.darkSurfaceHigh : AppColors.offWhiteCanvas,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.borderLight,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 19,
                color: isDark ? AppColors.tealBright : AppColors.tealPrimary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: textTheme.labelSmall),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScheduleSectionCard extends StatelessWidget {
  const _ScheduleSectionCard({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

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
                Text(title, style: textTheme.titleMedium),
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
