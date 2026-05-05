import 'package:hive/hive.dart';

part 'checkin_record.g.dart';

@HiveType(typeId: 1)
class CheckinRecord extends HiveObject {
  @HiveField(0)
  int sopId;

  @HiveField(1)
  int stepId;

  @HiveField(2)
  DateTime dateTime;

  @HiveField(3)
  bool skipped;

  CheckinRecord({
    required this.sopId,
    required this.stepId,
    required this.dateTime,
    this.skipped = false,
  });
}