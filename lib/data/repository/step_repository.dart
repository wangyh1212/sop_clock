import '../hive_service.dart';
import '../models/sop_step.dart';

class StepRepository {
  Future<List<SopStep>> getStepsBySopId(int sopId) async {
    final box = HiveService.stepBox;
    List<SopStep> steps = box.values.where((s) => s.sopId == sopId).toList();
    steps.sort((a, b) => a.order.compareTo(b.order));
    return steps;
  }

  Future<SopStep> addStep(int sopId, String name, bool required) async {
    final box = HiveService.stepBox;
    int maxOrder = box.values.where((s) => s.sopId == sopId).isNotEmpty
        ? box.values.where((s) => s.sopId == sopId).map((s) => s.order).reduce((a, b) => a > b ? a : b) + 1
        : 0;
    final step = SopStep(name: name, required: required, order: maxOrder, sopId: sopId);
    await box.add(step);
    return step;
  }

  Future<void> updateStep(SopStep step) async {
    await step.save();
  }

  Future<void> deleteStep(SopStep step) async {
    await step.delete();
    await _reorderSteps(step.sopId);
  }

  Future<void> reorderSteps(int sopId, List<SopStep> steps) async {
    for (int i = 0; i < steps.length; i++) {
      steps[i].order = i;
      await steps[i].save();
    }
  }

  Future<void> _reorderSteps(int sopId) async {
    List<SopStep> steps = await getStepsBySopId(sopId);
    for (int i = 0; i < steps.length; i++) {
      steps[i].order = i;
      await steps[i].save();
    }
  }
}