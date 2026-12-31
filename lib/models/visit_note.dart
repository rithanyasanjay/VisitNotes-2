enum VisitStatus {
  pending('Pending'),
  followUp('Follow-up'),
  completed('Completed');

  const VisitStatus(this.label);
  final String label;

  static VisitStatus fromName(String? value) {
    for (final status in VisitStatus.values) {
      if (status.name == value) return status;
    }
    return VisitStatus.pending;
  }
}

class VisitNote {
  const VisitNote({
    required this.id,
    required this.title,
    required this.clientName,
    required this.location,
    required this.category,
    required this.visitDate,
    required this.summary,
    required this.status,
    this.actionItems = const [],
    this.additionalNotes = '',
  });

  final String id;
  final String title;
  final String clientName;
  final String location;
  final String category;
  final DateTime visitDate;

  /// Purpose of the office visit.
  final String summary;
  final VisitStatus status;

  /// Required documents checklist lines for the visit.
  final List<String> actionItems;

  /// Extra reminders, token numbers, officer names, or follow-up notes.
  final String additionalNotes;

  VisitNote copyWith({
    String? id,
    String? title,
    String? clientName,
    String? location,
    String? category,
    DateTime? visitDate,
    String? summary,
    VisitStatus? status,
    List<String>? actionItems,
    String? additionalNotes,
  }) {
    return VisitNote(
      id: id ?? this.id,
      title: title ?? this.title,
      clientName: clientName ?? this.clientName,
      location: location ?? this.location,
      category: category ?? this.category,
      visitDate: visitDate ?? this.visitDate,
      summary: summary ?? this.summary,
      status: status ?? this.status,
      actionItems: actionItems ?? this.actionItems,
      additionalNotes: additionalNotes ?? this.additionalNotes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'clientName': clientName,
        'location': location,
        'category': category,
        'visitDate': visitDate.toIso8601String(),
        'summary': summary,
        'status': status.name,
        'actionItems': actionItems,
        'additionalNotes': additionalNotes,
      };

  factory VisitNote.fromJson(Map<String, dynamic> json) {
    final rawItems = json['actionItems'];
    final docs = rawItems is List
        ? rawItems.whereType<String>().toList()
        : const <String>[];
    return VisitNote(
      id: json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: json['title'] as String? ?? '',
      clientName: json['clientName'] as String? ?? '',
      location: json['location'] as String? ?? '',
      category: json['category'] as String? ?? 'Aadhaar',
      visitDate: DateTime.tryParse(json['visitDate'] as String? ?? '') ??
          DateTime.now(),
      summary: json['summary'] as String? ?? '',
      status: VisitStatus.fromName(json['status'] as String?),
      actionItems: docs,
      additionalNotes: json['additionalNotes'] as String? ?? '',
    );
  }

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
    return '${months[visitDate.month - 1]} ${visitDate.day}, ${visitDate.year}';
  }
}
