import 'package:hive/hive.dart';

part 'sop_step.g.dart';

@HiveType(typeId: 0)
class SopStep extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  bool required;

  @HiveField(2)
  int order;

  @HiveField(3)
  int sopId;

  SopStep({
    required this.name,
    required this.required,
    required this.order,
    required this.sopId,
  });
}