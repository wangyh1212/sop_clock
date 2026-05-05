import 'package:flutter/material.dart';

import '../../data/models/sop.dart';
import '../../data/repository/sop_repository.dart';
import '../../data/repository/step_repository.dart';
import '../../data/repository/checkin_repository.dart';
import '../../data/models/sop_step.dart';
import '../../data/models/checkin_record.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final SopRepository _sopRepository = SopRepository();
  final StepRepository _stepRepository = StepRepository();
  final CheckinRepository _checkinRepository = CheckinRepository();

  List<Sop> _sops = [];
  Sop? _selectedSop;
  List<SopStep> _steps = [];
  Map<String, Map<int, String>> _weekData = {};
  List<String> _weekDays = [];

  @override
  void initState() {
    super.initState();
    _loadSops();
  }

  Future<void> _loadSops() async {
    _sops = await _sopRepository.getAllSops();
    if (_sops.isNotEmpty && _selectedSop == null) {
      _selectedSop = _sops.first;
      await _loadWeekData();
    }
    setState(() {});
  }

  Future<void> _selectSop(Sop sop) async {
    _selectedSop = sop;
    await _loadWeekData();
  }

  Future<void> _loadWeekData() async {
    if (_selectedSop == null) return;

    _steps = await _stepRepository.getStepsBySopId(_selectedSop!.key as int);
    _weekDays = _getWeekDays();
    _weekData = {};

    for (var day in _weekDays) {
      DateTime date = _parseDate(day);
      List<CheckinRecord> records = await _checkinRepository.getRecordsByDate(
        _selectedSop!.key as int,
        date,
      );

      Map<int, String> dayData = {};
      for (var record in records) {
        if (record.skipped) {
          dayData[record.stepId] = '-';
        } else {
          dayData[record.stepId] = _formatTime(record.dateTime);
        }
      }
      _weekData[day] = dayData;
    }

    setState(() {});
  }

  List<String> _getWeekDays() {
    List<String> days = [];
    DateTime today = DateTime.now();
    DateTime weekStart = today.subtract(Duration(days: today.weekday - 1));

    for (int i = 0; i < 7; i++) {
      DateTime day = weekStart.add(Duration(days: i));
      days.add('${day.month}/${day.day}');
    }

    return days;
  }

  DateTime _parseDate(String dateStr) {
    List<String> parts = dateStr.split('/');
    DateTime today = DateTime.now();
    return DateTime(today.year, int.parse(parts[0]), int.parse(parts[1]));
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_sops.length > 1)
          Container(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: DropdownButton<Sop>(
                value: _selectedSop,
                isExpanded: true,
                underline: const SizedBox(),
                hint: const Text('选择SOP'),
                items: _sops.map((sop) {
                  return DropdownMenuItem(
                    value: sop,
                    child: Text(sop.name),
                  );
                }).toList(),
                onChanged: (sop) {
                  if (sop != null) {
                    _selectSop(sop);
                  }
                },
              ),
            ),
          ),
        Expanded(
          child: _selectedSop == null
              ? Center(
                  child: Text(
                    '暂无SOP',
                    style: TextStyle(fontSize: 18, color: Colors.grey[500]),
                  ),
                )
              : _steps.isEmpty
                  ? Center(
                      child: Text(
                        '该SOP暂无步骤',
                        style: TextStyle(fontSize: 18, color: Colors.grey[500]),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: const BorderRadius.all(Radius.circular(16)),
                            border: Border.all(color: Colors.grey[200]!),
                          ),
                          child: Column(
                            children: [
                              _buildTableHeader(),
                              ..._steps.map((step) => _buildTableRow(step)),
                            ],
                          ),
                        ),
                      ],
                    ),
        ),
      ],
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey)),
      ),
      child: Row(
        children: [
          const Expanded(
            flex: 2,
            child: Center(
              child: Text(
                '步骤',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          ..._weekDays.map((day) => Expanded(
                flex: 1,
                child: Center(
                  child: Text(
                    day,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildTableRow(SopStep step) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[100]!)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Row(
                children: [
                  if (step.required)
                    const Icon(Icons.star, color: Colors.red, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      step.name,
                      style: const TextStyle(fontSize: 16),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ..._weekDays.map((day) {
            String? time = _weekData[day]?[step.key as int];
            return Expanded(
              flex: 1,
              child: Center(
                child: Text(
                  time ?? '',
                  style: TextStyle(
                    fontSize: 14,
                    color: time == '-' ? Colors.grey[400] : Colors.black,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}