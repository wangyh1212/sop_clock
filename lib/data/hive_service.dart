import 'package:hive_flutter/hive_flutter.dart';

import 'models/sop.dart';
import 'models/sop_step.dart';
import 'models/checkin_record.dart';

class HiveService {
  static const String _sopBox = 'sops';
  static const String _stepBox = 'sop_steps';
  static const String _recordBox = 'checkin_records';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(SopAdapter());
    Hive.registerAdapter(SopStepAdapter());
    Hive.registerAdapter(CheckinRecordAdapter());
    await Hive.openBox<Sop>(_sopBox);
    await Hive.openBox<SopStep>(_stepBox);
    await Hive.openBox<CheckinRecord>(_recordBox);

    await _initializeDefaultSop();
  }

  static Future<void> _initializeDefaultSop() async {
    final sopBox = Hive.box<Sop>(_sopBox);
    if (sopBox.isEmpty) {
      final defaultSop = Sop(
        name: '每日打卡',
        createdAt: DateTime.now(),
        order: 0,
      );
      await sopBox.add(defaultSop);

      final stepBox = Hive.box<SopStep>(_stepBox);
      final defaultSteps = [
        SopStep(name: '早起', required: true, order: 0, sopId: 0),
        SopStep(name: '冥想', required: true, order: 1, sopId: 0),
        SopStep(name: '阅读', required: false, order: 2, sopId: 0),
        SopStep(name: '运动', required: false, order: 3, sopId: 0),
        SopStep(name: '睡前反思', required: true, order: 4, sopId: 0),
      ];
      for (var step in defaultSteps) {
        await stepBox.add(step);
      }
    }
  }

  static Box<Sop> get sopBox => Hive.box<Sop>(_sopBox);
  static Box<SopStep> get stepBox => Hive.box<SopStep>(_stepBox);
  static Box<CheckinRecord> get recordBox => Hive.box<CheckinRecord>(_recordBox);
}