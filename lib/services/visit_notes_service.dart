import 'package:material_ui/material_ui.dart';

import '../models/visit_note.dart';

class VisitNotesService extends ChangeNotifier {
  VisitNotesService() : _notes = _seedNotes();

  final List<VisitNote> _notes;

  List<VisitNote> get notes => List.unmodifiable(_notes);

  int get totalCount => _notes.length;

  int get completedCount =>
      _notes.where((note) => note.status == VisitStatus.completed).length;

  int get pendingCount =>
      _notes.where((note) => note.status == VisitStatus.pending).length;

  int get followUpCount =>
      _notes.where((note) => note.status == VisitStatus.followUp).length;

  VisitNote? getById(String id) {
    for (final note in _notes) {
      if (note.id == id) return note;
    }
    return null;
  }

  List<VisitNote> get recentNotes {
    final sorted = [..._notes]
      ..sort((a, b) => b.visitDate.compareTo(a.visitDate));
    return sorted.take(3).toList();
  }

  List<VisitNote> get upcomingVisits {
    final upcoming = _notes
        .where((note) => note.status != VisitStatus.completed)
        .toList()
      ..sort((a, b) => a.visitDate.compareTo(b.visitDate));
    return upcoming;
  }

  List<VisitNote> filterNotes({
    String query = '',
    VisitStatus? status,
  }) {
    final normalized = query.trim().toLowerCase();
    return _notes.where((note) {
      final matchesStatus = status == null || note.status == status;
      final matchesQuery = normalized.isEmpty ||
          note.title.toLowerCase().contains(normalized) ||
          note.clientName.toLowerCase().contains(normalized) ||
          note.location.toLowerCase().contains(normalized) ||
          note.category.toLowerCase().contains(normalized);
      return matchesStatus && matchesQuery;
    }).toList()
      ..sort((a, b) => b.visitDate.compareTo(a.visitDate));
  }

  VisitNote addNote({
    required String title,
    required String clientName,
    required String location,
    required String category,
    required DateTime visitDate,
    required String summary,
    VisitStatus status = VisitStatus.pending,
    List<String> actionItems = const [],
  }) {
    final note = VisitNote(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      clientName: clientName.trim(),
      location: location.trim(),
      category: category.trim(),
      visitDate: visitDate,
      summary: summary.trim(),
      status: status,
      actionItems: actionItems,
    );
    _notes.insert(0, note);
    notifyListeners();
    return note;
  }

  void updateStatus(String id, VisitStatus status) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) return;
    _notes[index] = _notes[index].copyWith(status: status);
    notifyListeners();
  }

  void deleteNote(String id) {
    _notes.removeWhere((note) => note.id == id);
    notifyListeners();
  }

  static List<VisitNote> _seedNotes() {
    final today = DateTime.now();
    return [
      VisitNote(
        id: 'vn-101',
        title: 'Quarterly Site Inspection',
        clientName: 'Harborview Logistics',
        location: 'Warehouse B, Dock 4',
        category: 'Inspection',
        visitDate: DateTime(today.year, today.month, today.day),
        summary:
            'Reviewed loading bay signage, safety clearances, and inventory '
            'barcode scanners. Minor lighting upgrade recommended near Dock 4.',
        status: VisitStatus.followUp,
        actionItems: const [
          'Send updated lighting quote to facility manager',
          'Schedule follow-up walkthrough next week',
        ],
      ),
      VisitNote(
        id: 'vn-102',
        title: 'Client Onboarding Kickoff',
        clientName: 'BluePeak Health Clinic',
        location: 'Suite 310, Downtown Medical',
        category: 'Client Visit',
        visitDate: DateTime(today.year, today.month, today.day + 2),
        summary:
            'Initial onboarding visit to confirm intake workflows, team roles, '
            'and reporting expectations for the rollout phase.',
        status: VisitStatus.pending,
        actionItems: const [
          'Share onboarding checklist PDF',
          'Confirm staff training date',
        ],
      ),
      VisitNote(
        id: 'vn-103',
        title: 'Equipment Maintenance Check',
        clientName: 'Northside Community Center',
        location: 'Main Mechanical Room',
        category: 'Maintenance',
        visitDate: DateTime(today.year, today.month, today.day - 2),
        summary:
            'Completed routine filter replacement and pressure calibration. '
            'All systems operating normally with no leaks detected.',
        status: VisitStatus.completed,
        actionItems: const [
          'Log serial numbers in asset register',
        ],
      ),
      VisitNote(
        id: 'vn-104',
        title: 'Partner Review Meeting',
        clientName: 'Clearwater Properties',
        location: '120 Oakwood Avenue',
        category: 'Review',
        visitDate: DateTime(today.year, today.month, today.day + 5),
        summary:
            'Prepare Q1 service summary and review tenant feedback trends '
            'before finalizing the annual renewal plan.',
        status: VisitStatus.pending,
        actionItems: const [
          'Compile Q1 response time metrics',
          'Bring printed renewal proposal',
        ],
      ),
    ];
  }
}
