import 'package:material_ui/material_ui.dart';

class GuideProgressService extends ChangeNotifier {
  final Map<String, Set<int>> _completedStepsByService = {};

  Set<int> completedStepsFor(String serviceId) {
    final steps = _completedStepsByService[serviceId];
    return steps == null ? const <int>{} : Set<int>.unmodifiable(steps);
  }

  int completedCountFor(String serviceId) =>
      _completedStepsByService[serviceId]?.length ?? 0;

  bool isStepCompleted(String serviceId, int stepIndex) =>
      _completedStepsByService[serviceId]?.contains(stepIndex) ?? false;

  void toggleStep(String serviceId, int stepIndex) {
    final steps = _completedStepsByService.putIfAbsent(
      serviceId,
      () => <int>{},
    );
    if (steps.contains(stepIndex)) {
      steps.remove(stepIndex);
    } else {
      steps.add(stepIndex);
    }
    notifyListeners();
  }

  void markStepCompleted(String serviceId, int stepIndex) {
    final steps = _completedStepsByService.putIfAbsent(
      serviceId,
      () => <int>{},
    );
    if (steps.add(stepIndex)) {
      notifyListeners();
    }
  }

  void resetService(String serviceId) {
    if (_completedStepsByService.remove(serviceId) != null) {
      notifyListeners();
    }
  }
}
