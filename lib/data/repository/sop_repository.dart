import '../hive_service.dart';
import '../models/sop.dart';

class SopRepository {
  Future<List<Sop>> getAllSops() async {
    final box = HiveService.sopBox;
    List<Sop> sops = box.values.toList();
    sops.sort((a, b) => a.order.compareTo(b.order));
    return sops;
  }

  Future<Sop?> getSopById(int id) async {
    final box = HiveService.sopBox;
    try {
      return box.values.firstWhere((s) => s.key == id);
    } catch (_) {
      return null;
    }
  }

  Future<Sop> addSop(String name) async {
    final box = HiveService.sopBox;
    int maxOrder = box.values.isNotEmpty
        ? box.values.map((s) => s.order).reduce((a, b) => a > b ? a : b) + 1
        : 0;
    final sop = Sop(name: name, createdAt: DateTime.now(), order: maxOrder);
    await box.add(sop);
    return sop;
  }

  Future<void> updateSop(Sop sop) async {
    await sop.save();
  }

  Future<void> deleteSop(Sop sop) async {
    final stepBox = HiveService.stepBox;
    final stepsToDelete = stepBox.values.where((s) => s.sopId == sop.key).toList();
    for (var step in stepsToDelete) {
      await step.delete();
    }
    await sop.delete();
    await _reorderSops();
  }

  Future<void> _reorderSops() async {
    List<Sop> sops = await getAllSops();
    for (int i = 0; i < sops.length; i++) {
      sops[i].order = i;
      await sops[i].save();
    }
  }
}