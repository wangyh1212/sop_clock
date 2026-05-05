import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../../data/repository/step_repository.dart';
import '../../data/models/sop_step.dart';

class SopScreen extends StatefulWidget {
  final int sopId;
  final String sopName;

  const SopScreen({
    super.key,
    required this.sopId,
    required this.sopName,
  });

  @override
  State<SopScreen> createState() => _SopScreenState();
}

class _SopScreenState extends State<SopScreen> {
  final StepRepository _stepRepository = StepRepository();
  List<SopStep> _steps = [];
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSteps();
  }

  Future<void> _loadSteps() async {
    _steps = await _stepRepository.getStepsBySopId(widget.sopId);
    setState(() {});
  }

  Future<void> _addStep() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    await _stepRepository.addStep(widget.sopId, name, true);
    _nameController.clear();
    await _loadSteps();
  }

  Future<void> _deleteStep(SopStep step) async {
    await _stepRepository.deleteStep(step);
    await _loadSteps();
  }

  Future<void> _toggleRequired(SopStep step) async {
    step.required = !step.required;
    await _stepRepository.updateStep(step);
    setState(() {});
  }

  Future<void> _showAddDialog() async {
    _nameController.clear();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('新增步骤'),
        content: TextField(
          controller: _nameController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: '输入步骤名称',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              _addStep();
              Navigator.pop(context);
            },
            child: const Text('添加'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '管理：${widget.sopName}',
          style: const TextStyle(
            fontSize: 18,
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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ElevatedButton(
            onPressed: _showAddDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 20),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
            ),
            child: const Text(
              '新增步骤',
              style: TextStyle(fontSize: 18),
            ),
          ),
          const SizedBox(height: 24),
          ..._steps.asMap().entries.map((entry) => _buildStepTile(entry.value)),
        ],
      ),
    );
  }

  Widget _buildStepTile(SopStep step) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Slidable(
        key: Key(step.key.toString()),
        endActionPane: ActionPane(
          motion: const ScrollMotion(),
          children: [
            SlidableAction(
              onPressed: (_) => _deleteStep(step),
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              icon: Icons.delete,
              label: '删除',
              borderRadius: const BorderRadius.all(Radius.circular(16)),
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    step.name,
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
                const SizedBox(width: 16),
                IconButton(
                  onPressed: () => _toggleRequired(step),
                  icon: Icon(
                    step.required ? Icons.star : Icons.star_border,
                    color: step.required ? Colors.red : Colors.grey,
                    size: 24,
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