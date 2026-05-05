import 'package:hive/hive.dart';

part 'sop.g.dart';

@HiveType(typeId: 2)
class Sop extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  DateTime createdAt;

  @HiveField(2)
  int order;

  Sop({
    required this.name,
    required this.createdAt,
    required this.order,
  });
}