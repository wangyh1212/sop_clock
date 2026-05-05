import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../../data/models/sop.dart';
import '../../data/repository/sop_repository.dart';
import '../../data/repository/checkin_repository.dart';
import 'checkin_screen.dart';
import 'sop_screen.dart';

class SopListScreen extends StatefulWidget {
  const SopListScreen({super.key});

  @override
  State<SopListScreen> createState() => _SopListScreenState();
}

class _SopListScreenState extends State<SopListScreen> {
  final SopRepository _sopRepository = SopRepository();
  final CheckinRepository _checkinRepository = CheckinRepository();
  List<Sop> _sops = [];

  @override
  void initState() {
    super.initState();
    _loadSops();
  }

  Future<void> _loadSops() async {
    _sops = await _sopRepository.getAllSops();
    setState(() {});
  }

  Future<void> _addSop() async {
    final nameController = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('新建SOP'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: '例如：起床SOP、睡前SOP',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, nameController.text),
            child: const Text('创建'),
          ),
        ],
      ),
    );

    if (result != null && result.trim().isNotEmpty) {
      await _sopRepository.addSop(result.trim());
      await _loadSops();
    }
  }

  Future<void> _editSop(Sop sop) async {
    final nameController = TextEditingController(text: sop.name);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('编辑SOP'),
        content: TextField(
          controller: nameController,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, nameController.text),
            child: const Text('保存'),
          ),
        ],
      ),
    );

    if (result != null && result.trim().isNotEmpty) {
      sop.name = result.trim();
      await _sopRepository.updateSop(sop);
      await _loadSops();
    }
  }

  Future<void> _deleteSop(Sop sop) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除SOP'),
        content: Text('确定要删除"${sop.name}"吗？该SOP下的所有步骤和打卡记录也会被删除。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _checkinRepository.deleteRecordsBySopId(sop.key as int);
      await _sopRepository.deleteSop(sop);
      await _loadSops();
    }
  }

  void _openSop(Sop sop) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckinScreen(sopId: sop.key as int, sopName: sop.name),
      ),
    );
  }

  void _manageSop(Sop sop) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SopScreen(sopId: sop.key as int, sopName: sop.name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _sops.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.list_alt, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    '暂无SOP',
                    style: TextStyle(fontSize: 18, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '点击右下角+创建第一个SOP',
                    style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _sops.length,
              itemBuilder: (context, index) {
                final sop = _sops[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Slidable(
                    key: Key(sop.key.toString()),
                    endActionPane: ActionPane(
                      motion: const ScrollMotion(),
                      children: [
                        SlidableAction(
                          onPressed: (_) => _editSop(sop),
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          icon: Icons.edit,
                          label: '编辑',
                          borderRadius: const BorderRadius.all(Radius.circular(16)),
                        ),
                        const SizedBox(width: 8),
                        SlidableAction(
                          onPressed: (_) => _deleteSop(sop),
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          icon: Icons.delete,
                          label: '删除',
                          borderRadius: const BorderRadius.all(Radius.circular(16)),
                        ),
                      ],
                    ),
                    child: GestureDetector(
                      onTap: () => _openSop(sop),
                      onLongPress: () => _manageSop(sop),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade200),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.check_circle_outline, color: Colors.black87, size: 28),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    sop.name,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '点击打卡 · 长按管理',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[500],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right, color: Colors.grey[400]),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addSop,
        backgroundColor: Colors.black,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}