import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/visit_note.dart';
import 'database_service.dart';

class VisitNotesService extends ChangeNotifier {
  VisitNotesService({AppDatabase? database})
      : _db = database ?? AppDatabase.instance,
        _notes = _seedNotes();

  static const String _legacyStorageKey = 'visit_notes_entries_v1';
  static const String _metaSeededKey = 'seeded_visit_notes';

  final AppDatabase _db;
  final List<VisitNote> _notes;
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;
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
          note.category.toLowerCase().contains(normalized) ||
          note.summary.toLowerCase().contains(normalized) ||
          note.additionalNotes.toLowerCase().contains(normalized) ||
          note.actionItems
              .any((doc) => doc.toLowerCase().contains(normalized));
      return matchesStatus && matchesQuery;
    }).toList()
      ..sort((a, b) => b.visitDate.compareTo(a.visitDate));
  }

  Future<void> load() async {
    try {
      final seeded = await _db.getMeta(_metaSeededKey);
      if (seeded == '1') {
        final stored = await _db.getAllNotes();
        _notes
          ..clear()
          ..addAll(stored);
      } else {
        // Migrate legacy SharedPreferences notes into SQLite once, else seed.
        final prefs = await SharedPreferences.getInstance();
        final raw = prefs.getString(_legacyStorageKey);
        if (raw != null && raw.isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            final migrated = decoded
                .whereType<Map<String, dynamic>>()
                .map(VisitNote.fromJson)
                .toList();
            _notes
              ..clear()
              ..addAll(migrated);
          }
        }
        await _db.replaceAllNotes(_notes);
        await _db.setMeta(_metaSeededKey, '1');
      }
    } catch (_) {
      // Keep in-memory seed notes if SQLite is unavailable.
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> _persistUpsert(VisitNote note) async {
    try {
      await _db.upsertNote(note);
    } catch (_) {
      // Keep in-memory state when SQLite is unavailable.
    }
  }

  Future<void> _persistDelete(String id) async {
    try {
      await _db.deleteNote(id);
    } catch (_) {
      // Keep in-memory state when SQLite is unavailable.
    }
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
    String additionalNotes = '',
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
      additionalNotes: additionalNotes.trim(),
    );
    _notes.insert(0, note);
    notifyListeners();
    _persistUpsert(note);
    return note;
  }

  VisitNote? updateNote({
    required String id,
    required String title,
    required String clientName,
    required String location,
    required String category,
    required DateTime visitDate,
    required String summary,
    required VisitStatus status,
    required List<String> actionItems,
    required String additionalNotes,
  }) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) return null;

    final updated = _notes[index].copyWith(
      title: title.trim(),
      clientName: clientName.trim(),
      location: location.trim(),
      category: category.trim(),
      visitDate: visitDate,
      summary: summary.trim(),
      status: status,
      actionItems: actionItems,
      additionalNotes: additionalNotes.trim(),
    );
    _notes[index] = updated;
    notifyListeners();
    _persistUpsert(updated);
    return updated;
  }

  void updateStatus(String id, VisitStatus status) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) return;
    final updated = _notes[index].copyWith(status: status);
    _notes[index] = updated;
    notifyListeners();
    _persistUpsert(updated);
  }

  void deleteNote(String id) {
    _notes.removeWhere((note) => note.id == id);
    notifyListeners();
    _persistDelete(id);
  }

  static List<VisitNote> _seedNotes() {
    final today = DateTime.now();
    return [
      VisitNote(
        id: 'vn-101',
        title: 'Aadhaar Address Update Visit',
        clientName: 'Aadhaar Seva Kendra',
        location: 'Ground Floor, Counter 1, Civic Plaza',
        category: 'Aadhaar',
        visitDate: DateTime(today.year, today.month, today.day),
        summary:
            'Update residential address and confirm mobile number linking '
            'after shifting to the new apartment.',
        status: VisitStatus.followUp,
        actionItems: const [
          'Original Aadhaar card',
          'Latest electricity bill (address proof)',
          'Registered mobile phone for OTP',
        ],
        additionalNotes:
            'Arrive before 10:30 AM. Carry ₹50 cash/UPI for demographic update fee.',
      ),
      VisitNote(
        id: 'vn-102',
        title: 'Passport Renewal Appointment',
        clientName: 'Regional Passport Office',
        location: 'Passport Seva Kendra, Counter 2',
        category: 'Passport',
        visitDate: DateTime(today.year, today.month, today.day + 2),
        summary:
            'Submit renewal documents, complete photo capture, and verify '
            'updated address details for the new 36-page booklet.',
        status: VisitStatus.pending,
        actionItems: const [
          'Printed appointment confirmation slip',
          'Original old passport + photocopies',
          'Aadhaar & address proof originals',
        ],
        additionalNotes:
            'Slot time: 11:00 AM. Reach Tower A gate 15 minutes early.',
      ),
      VisitNote(
        id: 'vn-103',
        title: 'Birth Certificate Certified Copy',
        clientName: 'Municipal Civil Registrar',
        location: 'City Hall, Room 108',
        category: 'Certificates',
        visitDate: DateTime(today.year, today.month, today.day - 2),
        summary:
            'Collected digitally signed certified extract and verified spelling '
            'of parent names on the final certificate.',
        status: VisitStatus.completed,
        actionItems: const [
          'Hospital issuance record',
          'Applicant ID proof copy',
        ],
        additionalNotes: 'Saved acknowledgement receipt and PDF backup.',
      ),
      VisitNote(
        id: 'vn-104',
        title: 'Employment Card Renewal',
        clientName: 'District Employment Office',
        location: 'Registration Hall, Desk 1',
        category: 'Employment',
        visitDate: DateTime(today.year, today.month, today.day + 5),
        summary:
            'Renew live employment exchange registration before expiry date '
            'and add latest degree certification to profile.',
        status: VisitStatus.pending,
        actionItems: const [
          'Existing employment exchange card',
          'Degree certificate original & copy',
          'Aadhaar card copy',
        ],
        additionalNotes: 'Check next renewal reminder date after stamping.',
      ),
    ];
  }
}
