enum ReminderOption {
  atTime('At time of visit', Duration.zero),
  min15('15 min before', Duration(minutes: 15)),
  min30('30 min before', Duration(minutes: 30)),
  hour1('1 hour before', Duration(hours: 1)),
  day1('1 day before', Duration(days: 1));

  const ReminderOption(this.label, this.offset);
  final String label;
  final Duration offset;

  static ReminderOption fromName(String? name) {
    for (final option in ReminderOption.values) {
      if (option.name == name) return option;
    }
    return ReminderOption.min30;
  }
}

class VisitAppointment {
  const VisitAppointment({
    required this.id,
    required this.title,
    required this.officeName,
    required this.location,
    required this.category,
    required this.dateTime,
    required this.purpose,
    this.reminderEnabled = true,
    this.reminderOption = ReminderOption.min30,
    this.isCompleted = false,
    this.notes = '',
  });

  final String id;
  final String title;
  final String officeName;
  final String location;
  final String category;
  final DateTime dateTime;
  final String purpose;
  final bool reminderEnabled;
  final ReminderOption reminderOption;
  final bool isCompleted;
  final String notes;

  DateTime get reminderDateTime => dateTime.subtract(reminderOption.offset);

  String get formattedDate {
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
    return '${months[dateTime.month - 1]} ${dateTime.day}, ${dateTime.year}';
  }

  String get monthAbbrev {
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    return months[dateTime.month - 1];
  }

  String get formattedTime => formatTimeFromDateTime(dateTime);

  String get formattedReminderTime =>
      formatTimeFromDateTime(reminderDateTime);

  String get reminderSummary =>
      reminderEnabled ? reminderOption.label : 'Alert off';

  static String formatTimeFromDateTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute $period';
  }

  VisitAppointment copyWith({
    String? id,
    String? title,
    String? officeName,
    String? location,
    String? category,
    DateTime? dateTime,
    String? purpose,
    bool? reminderEnabled,
    ReminderOption? reminderOption,
    bool? isCompleted,
    String? notes,
  }) {
    return VisitAppointment(
      id: id ?? this.id,
      title: title ?? this.title,
      officeName: officeName ?? this.officeName,
      location: location ?? this.location,
      category: category ?? this.category,
      dateTime: dateTime ?? this.dateTime,
      purpose: purpose ?? this.purpose,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderOption: reminderOption ?? this.reminderOption,
      isCompleted: isCompleted ?? this.isCompleted,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'officeName': officeName,
        'location': location,
        'category': category,
        'dateTime': dateTime.toIso8601String(),
        'purpose': purpose,
        'reminderEnabled': reminderEnabled,
        'reminderOption': reminderOption.name,
        'isCompleted': isCompleted,
        'notes': notes,
      };

  factory VisitAppointment.fromJson(Map<String, dynamic> json) {
    return VisitAppointment(
      id: json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: json['title'] as String? ?? '',
      officeName: json['officeName'] as String? ?? '',
      location: json['location'] as String? ?? '',
      category: json['category'] as String? ?? 'Aadhaar',
      dateTime: DateTime.tryParse(json['dateTime'] as String? ?? '') ??
          DateTime.now().add(const Duration(days: 1)),
      purpose: json['purpose'] as String? ?? '',
      reminderEnabled: json['reminderEnabled'] as bool? ?? true,
      reminderOption:
          ReminderOption.fromName(json['reminderOption'] as String?),
      isCompleted: json['isCompleted'] as bool? ?? false,
      notes: json['notes'] as String? ?? '',
    );
  }
}
