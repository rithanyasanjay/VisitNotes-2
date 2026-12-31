enum VisitStatus {
  pending('Pending'),
  followUp('Follow-up'),
  completed('Completed');

  const VisitStatus(this.label);
  final String label;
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
  });

  final String id;
  final String title;
  final String clientName;
  final String location;
  final String category;
  final DateTime visitDate;
  final String summary;
  final VisitStatus status;
  final List<String> actionItems;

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
