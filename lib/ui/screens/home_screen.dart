import 'package:flutter/material.dart';

import 'sop_list_screen.dart';
import 'review_screen.dart';
import 'sop_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const SopListScreen(),
    const ReviewScreen(),
  ];

  final List<String> _titles = [
    '我的SOP',
    '周复盘',
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _titles[_currentIndex],
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_currentIndex == 0)
            IconButton(
              icon: const Icon(Icons.settings, color: Colors.black),
              onPressed: () {
                _showSopListForManagement();
              },
            ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'SOP列表',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: '周复盘',
          ),
        ],
      ),
    );
  }

  void _showSopListForManagement() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const _SopManagementDialog(),
    );
  }
}

class _SopManagementDialog extends StatefulWidget {
  const _SopManagementDialog();

  @override
  State<_SopManagementDialog> createState() => _SopManagementDialogState();
}

class _SopManagementDialogState extends State<_SopManagementDialog> {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('选择要管理的SOP'),
      content: SizedBox(
        width: double.maxFinite,
        child: SopListScreen(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('关闭'),
        ),
      ],
    );
  }
}