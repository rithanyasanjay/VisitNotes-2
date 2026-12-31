import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DocumentChecklistService extends ChangeNotifier {
  static const String _storageKey = 'visit_notes_document_checklist_v1';

  final Map<String, Set<int>> _collectedByService = {};
  bool _isLoaded = false;
  DateTime? _lastSavedAt;

  bool get isLoaded => _isLoaded;
  DateTime? get lastSavedAt => _lastSavedAt;

  int get startedServicesCount =>
      _collectedByService.values.where((items) => items.isNotEmpty).length;

  int get totalCollectedDocuments => _collectedByService.values
      .fold<int>(0, (sum, items) => sum + items.length);

  Set<int> collectedIndicesFor(String serviceId) {
    final items = _collectedByService[serviceId];
    return items == null ? const <int>{} : Set<int>.unmodifiable(items);
  }

  int collectedCountFor(String serviceId) =>
      _collectedByService[serviceId]?.length ?? 0;

  bool isCollected(String serviceId, int documentIndex) =>
      _collectedByService[serviceId]?.contains(documentIndex) ?? false;

  double completionFractionFor(String serviceId, int totalDocuments) {
    if (totalDocuments <= 0) return 0;
    final collected = collectedCountFor(serviceId).clamp(0, totalDocuments);
    return collected / totalDocuments;
  }

  int completionPercentFor(String serviceId, int totalDocuments) =>
      (completionFractionFor(serviceId, totalDocuments) * 100).round();

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          _collectedByService.clear();
          decoded.forEach((serviceId, value) {
            if (value is List) {
              final indices = value.whereType<int>().toSet();
              if (indices.isNotEmpty) {
                _collectedByService[serviceId] = indices;
              }
            }
          });
        }
      }
    } catch (_) {
      // Keep in-memory state if local storage is unavailable in this environment.
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<bool> saveProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encodedMap = <String, List<int>>{};
      _collectedByService.forEach((serviceId, indices) {
        if (indices.isNotEmpty) {
          final sorted = indices.toList()..sort();
          encodedMap[serviceId] = sorted;
        }
      });
      await prefs.setString(_storageKey, jsonEncode(encodedMap));
      _lastSavedAt = DateTime.now();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> toggleDocument(String serviceId, int documentIndex) async {
    final items = _collectedByService.putIfAbsent(serviceId, () => <int>{});
    if (items.contains(documentIndex)) {
      items.remove(documentIndex);
      if (items.isEmpty) {
        _collectedByService.remove(serviceId);
      }
    } else {
      items.add(documentIndex);
    }
    notifyListeners();
    await saveProgress();
  }

  Future<void> markAllCollected(String serviceId, int totalDocuments) async {
    if (totalDocuments <= 0) return;
    _collectedByService[serviceId] =
        Set<int>.from(List<int>.generate(totalDocuments, (index) => index));
    notifyListeners();
    await saveProgress();
  }

  Future<void> resetService(String serviceId) async {
    final removed = _collectedByService.remove(serviceId);
    if (removed != null) {
      notifyListeners();
      await saveProgress();
    }
  }
}
