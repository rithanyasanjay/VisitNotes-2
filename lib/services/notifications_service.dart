import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_notification.dart';
import 'database_service.dart';

class NotificationsService extends ChangeNotifier {
  NotificationsService({AppDatabase? database})
      : _db = database ?? AppDatabase.instance,
        _items = _seedNotifications();

  static const String _legacyStorageKey = 'visit_notes_notifications_v1';
  static const String _metaSeededKey = 'seeded_notifications';

  final AppDatabase _db;
  final List<AppNotification> _items;
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;

  List<AppNotification> get items {
    final sorted = [..._items]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sorted;
  }

  int get totalCount => _items.length;
  int get unreadCount => _items.where((item) => !item.isRead).length;
  int get readCount => _items.where((item) => item.isRead).length;
  int get remindersCount =>
      _items.where((item) => item.type == NotificationType.reminder).length;
  int get updatesCount =>
      _items.where((item) => item.type == NotificationType.update).length;

  Future<void> load() async {
    try {
      final seeded = await _db.getMeta(_metaSeededKey);
      if (seeded == '1') {
        final stored = await _db.getAllNotifications();
        _items
          ..clear()
          ..addAll(stored);
      } else {
        // Migrate legacy SharedPreferences notifications into SQLite once.
        final prefs = await SharedPreferences.getInstance();
        final raw = prefs.getString(_legacyStorageKey);
        if (raw != null && raw.isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            final migrated = decoded
                .whereType<Map<String, dynamic>>()
                .map(AppNotification.fromJson)
                .toList();
            _items
              ..clear()
              ..addAll(migrated);
          }
        }
        await _db.replaceAllNotifications(_items);
        await _db.setMeta(_metaSeededKey, '1');
      }
    } catch (_) {
      // Keep in-memory seed notifications if SQLite is unavailable.
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> _persistUpsert(AppNotification item) async {
    try {
      await _db.upsertNotification(item);
    } catch (_) {
      // Keep in-memory state when SQLite is unavailable.
    }
  }

  Future<void> _persistMarkAllRead() async {
    try {
      await _db.markAllNotificationsRead();
    } catch (_) {
      // Keep in-memory state when SQLite is unavailable.
    }
  }

  Future<void> _persistDelete(String id) async {
    try {
      await _db.deleteNotification(id);
    } catch (_) {
      // Keep in-memory state when SQLite is unavailable.
    }
  }

  Future<void> _persistClearAll() async {
    try {
      await _db.clearNotifications();
    } catch (_) {
      // Keep in-memory state when SQLite is unavailable.
    }
  }

  Future<void> _persistReplaceAll(List<AppNotification> items) async {
    try {
      await _db.replaceAllNotifications(items);
    } catch (_) {
      // Keep in-memory state when SQLite is unavailable.
    }
  }

  void addNotification({
    required String title,
    required String message,
    required NotificationType type,
    String? categoryLabel,
    String? actionLabel,
  }) {
    final item = AppNotification(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      message: message.trim(),
      type: type,
      timestamp: DateTime.now(),
      categoryLabel: categoryLabel,
      actionLabel: actionLabel,
    );
    _items.insert(0, item);
    notifyListeners();
    _persistUpsert(item);
  }

  void markAsRead(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1 || _items[index].isRead) return;
    final updated = _items[index].copyWith(isRead: true);
    _items[index] = updated;
    notifyListeners();
    _persistUpsert(updated);
  }

  void toggleRead(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;
    final item = _items[index];
    final updated = item.copyWith(isRead: !item.isRead);
    _items[index] = updated;
    notifyListeners();
    _persistUpsert(updated);
  }

  void markAllRead() {
    var changed = false;
    for (int i = 0; i < _items.length; i++) {
      if (!_items[i].isRead) {
        _items[i] = _items[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (!changed) return;
    notifyListeners();
    _persistMarkAllRead();
  }

  AppNotification? deleteNotification(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return null;
    final removed = _items.removeAt(index);
    notifyListeners();
    _persistDelete(id);
    return removed;
  }

  void restoreNotification(AppNotification item) {
    if (_items.any((existing) => existing.id == item.id)) return;
    _items.add(item);
    notifyListeners();
    _persistUpsert(item);
  }

  void clearAll() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
    _persistClearAll();
  }

  void restoreDefaults() {
    _items
      ..clear()
      ..addAll(_seedNotifications());
    notifyListeners();
    _persistReplaceAll(_items);
  }

  static List<AppNotification> _seedNotifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'ntf-301',
        title: 'Aadhaar Update Visit Tomorrow',
        message:
            'Your scheduled slot at Aadhaar Seva Kendra is at 10:30 AM. '
            'Remember to carry your original Aadhaar card and address proof.',
        type: NotificationType.reminder,
        timestamp: now.subtract(const Duration(minutes: 25)),
        isRead: false,
        categoryLabel: 'Aadhaar',
        actionLabel: 'View Schedule',
      ),
      AppNotification(
        id: 'ntf-302',
        title: 'Passport Slot Verification Update',
        message:
            'Passport Seva Kendra counters open 15 minutes before your '
            'appointment. Keep your printed confirmation slip ready.',
        type: NotificationType.update,
        timestamp: now.subtract(const Duration(hours: 2)),
        isRead: false,
        categoryLabel: 'Passport',
        actionLabel: 'View Offices',
      ),
      AppNotification(
        id: 'ntf-303',
        title: 'Document Checklist Tip',
        message:
            'You can now mark each required document as collected and save '
            'your checklist progress directly on this device.',
        type: NotificationType.checklist,
        timestamp: now.subtract(const Duration(hours: 5)),
        isRead: false,
        categoryLabel: 'Certificates',
      ),
      AppNotification(
        id: 'ntf-304',
        title: 'PAN Correction Office Hours',
        message:
            'TIN-FC Facilitation Center lunch hours are 1:30 PM – 2:00 PM. '
            'Morning slots typically have shorter wait times.',
        type: NotificationType.update,
        timestamp: now.subtract(const Duration(days: 1, hours: 3)),
        isRead: true,
        categoryLabel: 'PAN',
      ),
      AppNotification(
        id: 'ntf-305',
        title: 'Birth Certificate Collected',
        message:
            'Great job! Your Municipal Civil Registrar visit was marked '
            'completed. Keep your acknowledgement receipt handy.',
        type: NotificationType.reminder,
        timestamp: now.subtract(const Duration(days: 2, hours: 1)),
        isRead: true,
        categoryLabel: 'Certificates',
      ),
      AppNotification(
        id: 'ntf-306',
        title: 'Welcome to Visit Notes 2.0',
        message:
            'Explore 8 government service categories, step-by-step guides, '
            'office directions, and offline checklists in one place.',
        type: NotificationType.system,
        timestamp: now.subtract(const Duration(days: 4)),
        isRead: true,
        categoryLabel: 'System',
      ),
    ];
  }
}
