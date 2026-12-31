import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TextScalePreset {
  const TextScalePreset({
    required this.scale,
    required this.keyName,
  });

  final double scale;
  final String keyName;
}

class AccessibilityService extends ChangeNotifier {
  static const String _keyTextScale = 'vn2_a11y_text_scale';
  static const String _keyLargeButtons = 'vn2_a11y_large_buttons';
  static const String _keyBoldText = 'vn2_a11y_bold_text';
  static const String _keyHighContrast = 'vn2_a11y_high_contrast';

  static const double minScale = 0.85;
  static const double maxScale = 1.50;

  static const List<TextScalePreset> presets = [
    TextScalePreset(scale: 0.90, keyName: 'small'),
    TextScalePreset(scale: 1.00, keyName: 'normal'),
    TextScalePreset(scale: 1.15, keyName: 'large'),
    TextScalePreset(scale: 1.35, keyName: 'xlarge'),
  ];

  double _textScale = 1.0;
  bool _largeButtons = false;
  bool _boldText = false;
  bool _highContrast = false;
  bool _isLoaded = false;

  double get textScale => _textScale;
  bool get largeButtons => _largeButtons;
  bool get boldText => _boldText;
  bool get highContrast => _highContrast;
  bool get isLoaded => _isLoaded;

  int get textScalePercent => (_textScale * 100).round();

  bool get hasCustomSettings =>
      (_textScale - 1.0).abs() > 0.01 ||
      _largeButtons ||
      _boldText ||
      _highContrast;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedScale = prefs.getDouble(_keyTextScale);
      if (savedScale != null) {
        _textScale = savedScale.clamp(minScale, maxScale);
      }
      _largeButtons = prefs.getBool(_keyLargeButtons) ?? false;
      _boldText = prefs.getBool(_keyBoldText) ?? false;
      _highContrast = prefs.getBool(_keyHighContrast) ?? false;
    } catch (_) {
      // Keep defaults if local storage is unavailable.
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_keyTextScale, _textScale);
      await prefs.setBool(_keyLargeButtons, _largeButtons);
      await prefs.setBool(_keyBoldText, _boldText);
      await prefs.setBool(_keyHighContrast, _highContrast);
    } catch (_) {
      // Ignore persistence failures in restricted environments.
    }
  }

  Future<void> setTextScale(double value) async {
    final clamped = value.clamp(minScale, maxScale);
    if ((_textScale - clamped).abs() < 0.005) return;
    _textScale = clamped;
    notifyListeners();
    await _persist();
  }

  Future<void> setLargeButtons(bool value) async {
    if (_largeButtons == value) return;
    _largeButtons = value;
    notifyListeners();
    await _persist();
  }

  Future<void> setBoldText(bool value) async {
    if (_boldText == value) return;
    _boldText = value;
    notifyListeners();
    await _persist();
  }

  Future<void> setHighContrast(bool value) async {
    if (_highContrast == value) return;
    _highContrast = value;
    notifyListeners();
    await _persist();
  }

  Future<void> resetDefaults() async {
    if (!hasCustomSettings) return;
    _textScale = 1.0;
    _largeButtons = false;
    _boldText = false;
    _highContrast = false;
    notifyListeners();
    await _persist();
  }
}

class AccessibilityScope extends InheritedNotifier<AccessibilityService> {
  const AccessibilityScope({
    super.key,
    required AccessibilityService service,
    required super.child,
  }) : super(notifier: service);

  static AccessibilityService of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AccessibilityScope>();
    assert(scope != null, 'No AccessibilityScope found in context.');
    return scope!.notifier!;
  }
}

extension AccessibilityContext on BuildContext {
  AccessibilityService get accessibility => AccessibilityScope.of(this);
}
