import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/app_notification.dart';
import '../models/visit_appointment.dart';
import '../models/visit_note.dart';

/// Persisted user account record stored in the `user_profiles` SQLite table.
class StoredUserRecord {
  const StoredUserRecord({
    required this.id,
    required this.fullName,
    required this.email,
    required this.mobileNumber,
    required this.passwordDigest,
    required this.avatarPresetIndex,
    required this.createdAt,
    required this.isActive,
  });

  final String id;
  final String fullName;
  final String email;
  final String mobileNumber;
  final String passwordDigest;
  final int avatarPresetIndex;
  final DateTime createdAt;
  final bool isActive;

  Map<String, Object?> toRow() => {
        'id': id,
        'full_name': fullName,
        'email': email.toLowerCase(),
        'mobile_number': mobileNumber,
        'password_digest': passwordDigest,
        'avatar_preset_index': avatarPresetIndex,
        'created_at': createdAt.toIso8601String(),
        'is_active': isActive ? 1 : 0,
      };

  factory StoredUserRecord.fromRow(Map<String, Object?> row) {
    return StoredUserRecord(
      id: row['id'] as String? ?? '',
      fullName: row['full_name'] as String? ?? '',
      email: (row['email'] as String? ?? '').toLowerCase(),
      mobileNumber: row['mobile_number'] as String? ?? '',
      passwordDigest: row['password_digest'] as String? ?? '',
      avatarPresetIndex: (row['avatar_preset_index'] as num?)?.toInt() ?? 0,
      createdAt:
          DateTime.tryParse(row['created_at'] as String? ?? '') ?? DateTime.now(),
      isActive: ((row['is_active'] as num?)?.toInt() ?? 0) == 1,
    );
  }
}

/// Snapshot of record counts stored in the local SQLite database.
class DatabaseSummary {
  const DatabaseSummary({
    this.profiles = 0,
    this.favorites = 0,
    this.notes = 0,
    this.appointments = 0,
    this.notifications = 0,
  });

  final int profiles;
  final int favorites;
  final int notes;
  final int appointments;
  final int notifications;

  int get totalRecords =>
      profiles + favorites + notes + appointments + notifications;
}

/// Local SQLite database manager for Visit Notes 2.0.
///
/// Permanently stores:
/// - `user_profiles`: registered accounts, avatar selection, active session
/// - `favorite_services`: bookmarked government service IDs
/// - `visit_notes`: office visit date, purpose, documents, and extra notes
/// - `appointments`: scheduled visits & reminder settings
/// - `notifications`: reminder alerts, updates, and read/unread history
/// - `app_meta`: internal flags (e.g. one-time seeding / language preference)
class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  static const String databaseName = 'visit_notes_2.db';
  static const int databaseVersion = 1;

  static const String tableUserProfiles = 'user_profiles';
  static const String tableFavoriteServices = 'favorite_services';
  static const String tableVisitNotes = 'visit_notes';
  static const String tableAppointments = 'appointments';
  static const String tableNotifications = 'notifications';
  static const String tableAppMeta = 'app_meta';

  Database? _db;
  Future<Database>? _opening;

  bool get isOpen => _db?.isOpen ?? false;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null && existing.isOpen) return existing;
    _opening ??= _open();
    try {
      final opened = await _opening!;
      _db = opened;
      return opened;
    } finally {
      _opening = null;
    }
  }

  Future<Database> _open() async {
    final dbDir = await getDatabasesPath();
    final fullPath = p.join(dbDir, databaseName);
    return openDatabase(
      fullPath,
      version: databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createIndexes(Database db) async {
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_favorites_saved_at '
      'ON $tableFavoriteServices (saved_at DESC)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_visit_notes_date '
      'ON $tableVisitNotes (visit_date DESC)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_appointments_datetime '
      'ON $tableAppointments (date_time ASC)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_notifications_timestamp '
      'ON $tableNotifications (timestamp DESC)',
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Preserve existing user data across schema updates.
    await _createIndexes(db);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableUserProfiles (
        id TEXT PRIMARY KEY,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        mobile_number TEXT NOT NULL UNIQUE,
        password_digest TEXT NOT NULL,
        avatar_preset_index INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableFavoriteServices (
        service_id TEXT PRIMARY KEY,
        saved_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableVisitNotes (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        client_name TEXT NOT NULL,
        location TEXT NOT NULL,
        category TEXT NOT NULL,
        visit_date TEXT NOT NULL,
        summary TEXT NOT NULL,
        status TEXT NOT NULL,
        action_items TEXT NOT NULL,
        additional_notes TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableAppointments (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        office_name TEXT NOT NULL,
        location TEXT NOT NULL,
        category TEXT NOT NULL,
        date_time TEXT NOT NULL,
        purpose TEXT NOT NULL,
        reminder_enabled INTEGER NOT NULL DEFAULT 1,
        reminder_option TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        notes TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableNotifications (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        type TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        is_read INTEGER NOT NULL DEFAULT 0,
        category_label TEXT,
        action_label TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableAppMeta (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await _createIndexes(db);
  }

  /// Ensures the database file is created and initialized on startup.
  Future<bool> initialize() async {
    try {
      await database;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<DatabaseSummary> getSummary() async {
    try {
      final db = await database;
      final counts = await Future.wait([
        _countRows(db, tableUserProfiles),
        _countRows(db, tableFavoriteServices),
        _countRows(db, tableVisitNotes),
        _countRows(db, tableAppointments),
        _countRows(db, tableNotifications),
      ]);
      return DatabaseSummary(
        profiles: counts[0],
        favorites: counts[1],
        notes: counts[2],
        appointments: counts[3],
        notifications: counts[4],
      );
    } catch (_) {
      return const DatabaseSummary();
    }
  }

  Future<int> _countRows(Database db, String table) async {
    final result = await db.rawQuery('SELECT COUNT(*) FROM $table');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ---------------------------------------------------------------------------
  // Metadata helpers
  // ---------------------------------------------------------------------------

  Future<String?> getMeta(String key) async {
    final db = await database;
    final rows = await db.query(
      tableAppMeta,
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  Future<void> setMeta(String key, String value) async {
    final db = await database;
    await db.insert(
      tableAppMeta,
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---------------------------------------------------------------------------
  // User profiles & active session
  // ---------------------------------------------------------------------------

  Future<List<StoredUserRecord>> getAllUsers() async {
    final db = await database;
    final rows = await db.query(
      tableUserProfiles,
      orderBy: 'created_at ASC',
    );
    return rows.map(StoredUserRecord.fromRow).toList();
  }

  Future<void> upsertUser(StoredUserRecord record) async {
    final db = await database;
    await db.insert(
      tableUserProfiles,
      record.toRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> setActiveUser(String userId) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(tableUserProfiles, {'is_active': 0});
      await txn.update(
        tableUserProfiles,
        {'is_active': 1},
        where: 'id = ?',
        whereArgs: [userId],
      );
    });
  }

  Future<void> clearActiveUser() async {
    final db = await database;
    await db.update(tableUserProfiles, {'is_active': 0});
  }

  Future<void> deleteUser(String userId) async {
    final db = await database;
    await db.delete(
      tableUserProfiles,
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // ---------------------------------------------------------------------------
  // Favourite services
  // ---------------------------------------------------------------------------

  Future<List<String>> getFavoriteIds() async {
    final db = await database;
    final rows = await db.query(
      tableFavoriteServices,
      columns: ['service_id'],
      orderBy: 'saved_at DESC',
    );
    return rows
        .map((row) => row['service_id'] as String?)
        .whereType<String>()
        .toList();
  }

  Future<void> addFavorite(String serviceId) async {
    final db = await database;
    await db.insert(
      tableFavoriteServices,
      {
        'service_id': serviceId,
        'saved_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeFavorite(String serviceId) async {
    final db = await database;
    await db.delete(
      tableFavoriteServices,
      where: 'service_id = ?',
      whereArgs: [serviceId],
    );
  }

  Future<void> clearFavorites() async {
    final db = await database;
    await db.delete(tableFavoriteServices);
  }

  Future<void> replaceFavorites(List<String> ids) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(tableFavoriteServices);
      final baseTime = DateTime.now();
      for (var i = 0; i < ids.length; i++) {
        await txn.insert(
          tableFavoriteServices,
          {
            'service_id': ids[i],
            // Preserve order so index 0 appears first when queried DESC.
            'saved_at': baseTime.subtract(Duration(milliseconds: i)).toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Visit notes
  // ---------------------------------------------------------------------------

  Future<List<VisitNote>> getAllNotes() async {
    final db = await database;
    final rows = await db.query(
      tableVisitNotes,
      orderBy: 'visit_date DESC',
    );
    return rows.map(_noteFromRow).toList();
  }

  Future<void> upsertNote(VisitNote note) async {
    final db = await database;
    await db.insert(
      tableVisitNotes,
      _noteToRow(note),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteNote(String id) async {
    final db = await database;
    await db.delete(
      tableVisitNotes,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> replaceAllNotes(List<VisitNote> notes) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(tableVisitNotes);
      for (final note in notes) {
        await txn.insert(
          tableVisitNotes,
          _noteToRow(note),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Map<String, Object?> _noteToRow(VisitNote note) => {
        'id': note.id,
        'title': note.title,
        'client_name': note.clientName,
        'location': note.location,
        'category': note.category,
        'visit_date': note.visitDate.toIso8601String(),
        'summary': note.summary,
        'status': note.status.name,
        'action_items': jsonEncode(note.actionItems),
        'additional_notes': note.additionalNotes,
      };

  VisitNote _noteFromRow(Map<String, Object?> row) {
    List<String> items = const [];
    final rawItems = row['action_items'] as String?;
    if (rawItems != null && rawItems.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawItems);
        if (decoded is List) {
          items = decoded.whereType<String>().toList();
        }
      } catch (_) {
        items = const [];
      }
    }
    return VisitNote(
      id: row['id'] as String? ?? '',
      title: row['title'] as String? ?? '',
      clientName: row['client_name'] as String? ?? '',
      location: row['location'] as String? ?? '',
      category: row['category'] as String? ?? 'Aadhaar',
      visitDate: DateTime.tryParse(row['visit_date'] as String? ?? '') ??
          DateTime.now(),
      summary: row['summary'] as String? ?? '',
      status: VisitStatus.fromName(row['status'] as String?),
      actionItems: items,
      additionalNotes: row['additional_notes'] as String? ?? '',
    );
  }

  // ---------------------------------------------------------------------------
  // Visit appointments & reminders
  // ---------------------------------------------------------------------------

  Future<List<VisitAppointment>> getAllAppointments() async {
    final db = await database;
    final rows = await db.query(
      tableAppointments,
      orderBy: 'date_time ASC',
    );
    return rows.map(_appointmentFromRow).toList();
  }

  Future<void> upsertAppointment(VisitAppointment appointment) async {
    final db = await database;
    await db.insert(
      tableAppointments,
      _appointmentToRow(appointment),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteAppointment(String id) async {
    final db = await database;
    await db.delete(
      tableAppointments,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> replaceAllAppointments(List<VisitAppointment> items) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(tableAppointments);
      for (final item in items) {
        await txn.insert(
          tableAppointments,
          _appointmentToRow(item),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Map<String, Object?> _appointmentToRow(VisitAppointment item) => {
        'id': item.id,
        'title': item.title,
        'office_name': item.officeName,
        'location': item.location,
        'category': item.category,
        'date_time': item.dateTime.toIso8601String(),
        'purpose': item.purpose,
        'reminder_enabled': item.reminderEnabled ? 1 : 0,
        'reminder_option': item.reminderOption.name,
        'is_completed': item.isCompleted ? 1 : 0,
        'notes': item.notes,
      };

  VisitAppointment _appointmentFromRow(Map<String, Object?> row) {
    return VisitAppointment(
      id: row['id'] as String? ?? '',
      title: row['title'] as String? ?? '',
      officeName: row['office_name'] as String? ?? '',
      location: row['location'] as String? ?? '',
      category: row['category'] as String? ?? 'Aadhaar',
      dateTime: DateTime.tryParse(row['date_time'] as String? ?? '') ??
          DateTime.now().add(const Duration(days: 1)),
      purpose: row['purpose'] as String? ?? '',
      reminderEnabled: ((row['reminder_enabled'] as num?)?.toInt() ?? 1) == 1,
      reminderOption:
          ReminderOption.fromName(row['reminder_option'] as String?),
      isCompleted: ((row['is_completed'] as num?)?.toInt() ?? 0) == 1,
      notes: row['notes'] as String? ?? '',
    );
  }

  // ---------------------------------------------------------------------------
  // Notifications & reminder history
  // ---------------------------------------------------------------------------

  Future<List<AppNotification>> getAllNotifications() async {
    final db = await database;
    final rows = await db.query(
      tableNotifications,
      orderBy: 'timestamp DESC',
    );
    return rows.map(_notificationFromRow).toList();
  }

  Future<void> upsertNotification(AppNotification item) async {
    final db = await database;
    await db.insert(
      tableNotifications,
      _notificationToRow(item),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> markAllNotificationsRead() async {
    final db = await database;
    await db.update(tableNotifications, {'is_read': 1});
  }

  Future<void> deleteNotification(String id) async {
    final db = await database;
    await db.delete(
      tableNotifications,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearNotifications() async {
    final db = await database;
    await db.delete(tableNotifications);
  }

  Future<void> replaceAllNotifications(List<AppNotification> items) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(tableNotifications);
      for (final item in items) {
        await txn.insert(
          tableNotifications,
          _notificationToRow(item),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Map<String, Object?> _notificationToRow(AppNotification item) => {
        'id': item.id,
        'title': item.title,
        'message': item.message,
        'type': item.type.name,
        'timestamp': item.timestamp.toIso8601String(),
        'is_read': item.isRead ? 1 : 0,
        'category_label': item.categoryLabel,
        'action_label': item.actionLabel,
      };

  AppNotification _notificationFromRow(Map<String, Object?> row) {
    return AppNotification(
      id: row['id'] as String? ?? '',
      title: row['title'] as String? ?? '',
      message: row['message'] as String? ?? '',
      type: NotificationType.fromName(row['type'] as String?),
      timestamp: DateTime.tryParse(row['timestamp'] as String? ?? '') ??
          DateTime.now(),
      isRead: ((row['is_read'] as num?)?.toInt() ?? 0) == 1,
      categoryLabel: row['category_label'] as String?,
      actionLabel: row['action_label'] as String?,
    );
  }

  Future<void> close() async {
    final existing = _db;
    _db = null;
    if (existing != null && existing.isOpen) {
      await existing.close();
    }
  }
}
