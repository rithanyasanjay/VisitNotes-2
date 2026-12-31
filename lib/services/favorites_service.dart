import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/government_service.dart';
import 'database_service.dart';
import 'government_services_data.dart';

class FavoritesService extends ChangeNotifier {
  FavoritesService({AppDatabase? database})
      : _db = database ?? AppDatabase.instance;

  static const String _legacyStorageKey = 'visit_notes_favorite_services_v1';
  static const String _metaSeededKey = 'seeded_favorites';

  final AppDatabase _db;
  final List<String> _favoriteIds = [];
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;
  int get count => _favoriteIds.length;
  List<String> get favoriteIds => List.unmodifiable(_favoriteIds);

  bool isFavorite(String serviceId) => _favoriteIds.contains(serviceId);

  List<GovernmentService> get savedServices {
    final result = <GovernmentService>[];
    for (final id in _favoriteIds) {
      for (final service in GovernmentServicesData.services) {
        if (service.id == id) {
          result.add(service);
          break;
        }
      }
    }
    return result;
  }

  Future<void> load() async {
    try {
      final seeded = await _db.getMeta(_metaSeededKey);
      if (seeded == '1') {
        final savedIds = await _db.getFavoriteIds();
        _favoriteIds
          ..clear()
          ..addAll(savedIds);
      } else {
        // Migrate any legacy SharedPreferences favourites into SQLite once.
        final prefs = await SharedPreferences.getInstance();
        final legacy = prefs.getStringList(_legacyStorageKey);
        if (legacy != null && legacy.isNotEmpty) {
          _favoriteIds
            ..clear()
            ..addAll(legacy);
          await _db.replaceFavorites(legacy);
        }
        await _db.setMeta(_metaSeededKey, '1');
      }
    } catch (_) {
      // Keep in-memory state if SQLite is unavailable (e.g. widget tests).
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  /// Toggles a service's favourite state and returns true if now saved.
  Future<bool> toggleFavorite(String serviceId) async {
    final nowFavorite = !_favoriteIds.contains(serviceId);
    if (nowFavorite) {
      _favoriteIds.insert(0, serviceId);
    } else {
      _favoriteIds.remove(serviceId);
    }
    notifyListeners();
    try {
      if (nowFavorite) {
        await _db.addFavorite(serviceId);
      } else {
        await _db.removeFavorite(serviceId);
      }
    } catch (_) {
      // Keep in-memory state when SQLite is unavailable.
    }
    return nowFavorite;
  }

  Future<void> addFavorite(String serviceId) async {
    if (_favoriteIds.contains(serviceId)) return;
    _favoriteIds.insert(0, serviceId);
    notifyListeners();
    try {
      await _db.addFavorite(serviceId);
    } catch (_) {
      // Keep in-memory state when SQLite is unavailable.
    }
  }

  Future<void> removeFavorite(String serviceId) async {
    if (!_favoriteIds.remove(serviceId)) return;
    notifyListeners();
    try {
      await _db.removeFavorite(serviceId);
    } catch (_) {
      // Keep in-memory state when SQLite is unavailable.
    }
  }

  Future<void> clearAll() async {
    if (_favoriteIds.isEmpty) return;
    _favoriteIds.clear();
    notifyListeners();
    try {
      await _db.clearFavorites();
    } catch (_) {
      // Keep in-memory state when SQLite is unavailable.
    }
  }
}
