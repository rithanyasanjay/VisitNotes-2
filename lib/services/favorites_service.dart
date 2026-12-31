import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/government_service.dart';
import 'government_services_data.dart';

class FavoritesService extends ChangeNotifier {
  static const String _storageKey = 'visit_notes_favorite_services_v1';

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
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_storageKey);
      if (saved != null) {
        _favoriteIds
          ..clear()
          ..addAll(saved);
      }
    } catch (_) {
      // Keep in-memory state if local storage is unavailable.
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<bool> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_storageKey, _favoriteIds);
      return true;
    } catch (_) {
      return false;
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
    await _persist();
    return nowFavorite;
  }

  Future<void> addFavorite(String serviceId) async {
    if (_favoriteIds.contains(serviceId)) return;
    _favoriteIds.insert(0, serviceId);
    notifyListeners();
    await _persist();
  }

  Future<void> removeFavorite(String serviceId) async {
    if (!_favoriteIds.remove(serviceId)) return;
    notifyListeners();
    await _persist();
  }

  Future<void> clearAll() async {
    if (_favoriteIds.isEmpty) return;
    _favoriteIds.clear();
    notifyListeners();
    await _persist();
  }
}
