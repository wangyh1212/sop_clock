import '../hive_service.dart';
import '../models/checkin_record.dart';

class CheckinRepository {
  Future<void> addRecord(int sopId, int stepId, DateTime dateTime, {bool skipped = false}) async {
    final box = HiveService.recordBox;
    final record = CheckinRecord(
      sopId: sopId,
      stepId: stepId,
      dateTime: dateTime,
      skipped: skipped,
    );
    await box.add(record);
  }

  Future<List<CheckinRecord>> getRecordsByDate(int sopId, DateTime date) async {
    final box = HiveService.recordBox;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return box.values
        .where((record) =>
            record.sopId == sopId &&
            record.dateTime.isAfter(startOfDay) &&
            record.dateTime.isBefore(endOfDay))
        .toList();
  }

  Future<List<CheckinRecord>> getRecordsByWeek(int sopId, DateTime date) async {
    final box = HiveService.recordBox;
    final weekStart = date.subtract(Duration(days: date.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));

    return box.values
        .where((record) =>
            record.sopId == sopId &&
            record.dateTime.isAfter(weekStart) &&
            record.dateTime.isBefore(weekEnd))
        .toList();
  }

  Future<bool> hasCheckedInToday(int sopId, int stepId) async {
    final today = DateTime.now();
    final records = await getRecordsByDate(sopId, today);
    return records.any((r) => r.stepId == stepId);
  }

  Future<void> deleteRecordsBySopId(int sopId) async {
    final box = HiveService.recordBox;
    final recordsToDelete = box.values.where((r) => r.sopId == sopId).toList();
    for (var record in recordsToDelete) {
      await record.delete();
    }
  }
}