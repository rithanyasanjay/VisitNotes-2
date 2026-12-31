import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/visit_appointment.dart';
import 'database_service.dart';

class AppointmentsService extends ChangeNotifier {
  AppointmentsService({AppDatabase? database})
      : _db = database ?? AppDatabase.instance,
        _appointments = _seedAppointments();

  static const String _legacyStorageKey = 'visit_notes_appointments_v1';
  static const String _metaSeededKey = 'seeded_appointments';

  final AppDatabase _db;
  final List<VisitAppointment> _appointments;
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;

  List<VisitAppointment> get upcomingAppointments {
    final items = _appointments.where((item) => !item.isCompleted).toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return items;
  }

  List<VisitAppointment> get completedAppointments {
    final items = _appointments.where((item) => item.isCompleted).toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return items;
  }

  List<VisitAppointment> get activeReminders => upcomingAppointments
      .where((item) => item.reminderEnabled)
      .toList();

  int get upcomingCount => _appointments.where((item) => !item.isCompleted).length;
  int get completedCount => _appointments.where((item) => item.isCompleted).length;
  int get activeRemindersCount => activeReminders.length;

  Future<void> load() async {
    try {
      final seeded = await _db.getMeta(_metaSeededKey);
      if (seeded == '1') {
        final stored = await _db.getAllAppointments();
        _appointments
          ..clear()
          ..addAll(stored);
      } else {
        // Migrate legacy SharedPreferences appointments into SQLite once.
        final prefs = await SharedPreferences.getInstance();
        final raw = prefs.getString(_legacyStorageKey);
        if (raw != null && raw.isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            final migrated = decoded
                .whereType<Map<String, dynamic>>()
                .map(VisitAppointment.fromJson)
                .toList();
            _appointments
              ..clear()
              ..addAll(migrated);
          }
        }
        await _db.replaceAllAppointments(_appointments);
        await _db.setMeta(_metaSeededKey, '1');
      }
    } catch (_) {
      // Keep in-memory seed appointments if SQLite is unavailable.
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> _persistUpsert(VisitAppointment appointment) async {
    try {
      await _db.upsertAppointment(appointment);
    } catch (_) {
      // Keep in-memory state when SQLite is unavailable.
    }
  }

  Future<void> _persistDelete(String id) async {
    try {
      await _db.deleteAppointment(id);
    } catch (_) {
      // Keep in-memory state when SQLite is unavailable.
    }
  }

  VisitAppointment addAppointment({
    required String title,
    required String officeName,
    required String location,
    required String category,
    required DateTime dateTime,
    required String purpose,
    required bool reminderEnabled,
    required ReminderOption reminderOption,
    String notes = '',
  }) {
    final appointment = VisitAppointment(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      officeName: officeName.trim(),
      location: location.trim(),
      category: category.trim(),
      dateTime: dateTime,
      purpose: purpose.trim(),
      reminderEnabled: reminderEnabled,
      reminderOption: reminderOption,
      notes: notes.trim(),
    );
    _appointments.insert(0, appointment);
    notifyListeners();
    _persistUpsert(appointment);
    return appointment;
  }

  VisitAppointment? updateAppointment({
    required String id,
    required String title,
    required String officeName,
    required String location,
    required String category,
    required DateTime dateTime,
    required String purpose,
    required bool reminderEnabled,
    required ReminderOption reminderOption,
    required bool isCompleted,
    String notes = '',
  }) {
    final index = _appointments.indexWhere((item) => item.id == id);
    if (index == -1) return null;

    final updated = _appointments[index].copyWith(
      title: title.trim(),
      officeName: officeName.trim(),
      location: location.trim(),
      category: category.trim(),
      dateTime: dateTime,
      purpose: purpose.trim(),
      reminderEnabled: reminderEnabled,
      reminderOption: reminderOption,
      isCompleted: isCompleted,
      notes: notes.trim(),
    );
    _appointments[index] = updated;
    notifyListeners();
    _persistUpsert(updated);
    return updated;
  }

  void toggleCompleted(String id) {
    final index = _appointments.indexWhere((item) => item.id == id);
    if (index == -1) return;
    final item = _appointments[index];
    final updated = item.copyWith(isCompleted: !item.isCompleted);
    _appointments[index] = updated;
    notifyListeners();
    _persistUpsert(updated);
  }

  void toggleReminder(String id) {
    final index = _appointments.indexWhere((item) => item.id == id);
    if (index == -1) return;
    final item = _appointments[index];
    final updated = item.copyWith(reminderEnabled: !item.reminderEnabled);
    _appointments[index] = updated;
    notifyListeners();
    _persistUpsert(updated);
  }

  void deleteAppointment(String id) {
    _appointments.removeWhere((item) => item.id == id);
    notifyListeners();
    _persistDelete(id);
  }

  static List<VisitAppointment> _seedAppointments() {
    final now = DateTime.now();
    return [
      VisitAppointment(
        id: 'apt-201',
        title: 'Aadhaar Address Update Slot',
        officeName: 'Aadhaar Seva Kendra',
        location: 'Ground Floor, Counter 1',
        category: 'Aadhaar',
        dateTime: DateTime(now.year, now.month, now.day + 1, 10, 30),
        purpose: 'Submit electricity bill for residential address update.',
        reminderEnabled: true,
        reminderOption: ReminderOption.hour1,
        notes: 'Carry original Aadhaar card & active mobile for OTP.',
      ),
      VisitAppointment(
        id: 'apt-202',
        title: 'Passport Renewal Verification',
        officeName: 'Passport Seva Kendra',
        location: 'Tower A, Counter 2',
        category: 'Passport',
        dateTime: DateTime(now.year, now.month, now.day + 3, 11, 15),
        purpose: 'Biometrics and counter verification for 36-page renewal.',
        reminderEnabled: true,
        reminderOption: ReminderOption.day1,
        notes: 'Arrive 15 minutes before the appointment window.',
      ),
      VisitAppointment(
        id: 'apt-203',
        title: 'PAN Correction Submission',
        officeName: 'Income Tax Facilitation Center',
        location: 'TIN-FC Desk, Window 4',
        category: 'PAN',
        dateTime: DateTime(now.year, now.month, now.day + 5, 14, 0),
        purpose: 'Submit signed correction form and ID proof copies.',
        reminderEnabled: false,
        reminderOption: ReminderOption.min30,
      ),
      VisitAppointment(
        id: 'apt-204',
        title: 'Birth Certificate Collection',
        officeName: 'Municipal Civil Registrar',
        location: 'City Hall, Room 108',
        category: 'Certificates',
        dateTime: DateTime(now.year, now.month, now.day - 2, 10, 0),
        purpose: 'Collected digitally signed birth extract.',
        reminderEnabled: false,
        reminderOption: ReminderOption.min30,
        isCompleted: true,
      ),
    ];
  }
}
