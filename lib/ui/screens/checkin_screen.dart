import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/repository/step_repository.dart';
import '../../data/repository/checkin_repository.dart';
import '../../data/models/sop_step.dart';

class CheckinScreen extends StatefulWidget {
  final int sopId;
  final String sopName;

  const CheckinScreen({
    super.key,
    required this.sopId,
    required this.sopName,
  });

  @override
  State<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends State<CheckinScreen> {
  final StepRepository _stepRepository = StepRepository();
  final CheckinRepository _checkinRepository = CheckinRepository();
  List<SopStep> _steps = [];
  Map<int, bool> _checkedToday = {};
  Map<int, String> _checkinTimes = {};

  @override
  void initState() {
    super.initState();
    _loadSteps();
  }

  Future<void> _loadSteps() async {
    _steps = await _stepRepository.getStepsBySopId(widget.sopId);
    for (var step in _steps) {
      _checkedToday[step.key as int] = await _checkinRepository.hasCheckedInToday(widget.sopId, step.key as int);
    }
    setState(() {});
  }

  Future<void> _checkin(SopStep step) async {
    if (_checkedToday[step.key as int] == true) {
      return;
    }

    await _checkinRepository.addRecord(
      widget.sopId,
      step.key as int,
      DateTime.now(),
    );

    _checkedToday[step.key as int] = true;
    _checkinTimes[step.key as int] = _formatTime(DateTime.now());

    _triggerHaptic();

    setState(() {});
  }

  Future<void> _skip(SopStep step) async {
    if (_checkedToday[step.key as int] == true) {
      return;
    }

    await _checkinRepository.addRecord(
      widget.sopId,
      step.key as int,
      DateTime.now(),
      skipped: true,
    );

    _checkedToday[step.key as int] = true;
    _checkinTimes[step.key as int] = '跳过';

    _triggerHaptic();

    setState(() {});
  }

  void _triggerHaptic() {
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {
    }
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.sopName,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      backgroundColor: Colors.white,
      body: _steps.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.list_alt, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    '暂无步骤',
                    style: TextStyle(fontSize: 18, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '请在SOP管理中添加步骤',
                    style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 16),
                ..._steps.map((step) => _buildStepCard(step)),
              ],
            ),
    );
  }

  Widget _buildStepCard(SopStep step) {
    bool checked = _checkedToday[step.key as int] ?? false;
    String? time = _checkinTimes[step.key as int];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: checked ? Colors.grey[100] : Colors.white,
          borderRadius: const BorderRadius.all(Radius.circular(24)),
          border: Border.all(color: checked ? Colors.grey[300]! : Colors.grey[200]!),
        ),
        child: InkWell(
          borderRadius: const BorderRadius.all(Radius.circular(24)),
          onTap: () => _checkin(step),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: checked ? Colors.green[100] : Colors.grey[100],
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                  ),
                  child: Icon(
                    checked ? Icons.check : Icons.circle_outlined,
                    size: 28,
                    color: checked ? Colors.green : Colors.grey[400],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.name,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: checked ? Colors.grey[500] : Colors.black,
                        ),
                      ),
                      if (step.required)
                        const Text(
                          '必做',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.red,
                          ),
                        ),
                    ],
                  ),
                ),
                if (checked && time != null)
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 18,
                      color: time == '跳过' ? Colors.grey[400] : Colors.green,
                    ),
                  ),
                if (!checked && !step.required)
                  TextButton(
                    onPressed: (() => _skip(step)),
                    child: Text(
                      '跳过',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}