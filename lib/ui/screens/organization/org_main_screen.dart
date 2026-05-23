import 'package:flutter/material.dart';
import 'org_tasks_screen.dart';
import '../shared/profile_screen.dart';
import 'create_task_screen.dart';

class OrganizationMainScreen extends StatefulWidget {
  const OrganizationMainScreen({super.key});

  @override
  State<OrganizationMainScreen> createState() => _OrganizationMainScreenState();
}

class _OrganizationMainScreenState extends State<OrganizationMainScreen> {
  int _currentIndex = 0;

  final List<Widget> _layoutViews = [
    const OrganizationTasksScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentIndex == 0 ? "Management Console" : "Profile Setup Context",
        ),
      ),
      body: IndexedStack(index: _currentIndex, children: _layoutViews),
      floatingActionButton: _currentIndex != 0
          ? null
          : FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CreateTaskScreen()),
                );
              },
              label: const Text("Deploy Task"),
              icon: const Icon(Icons.add),
              backgroundColor: const Color(0xFF1B5E20),
              foregroundColor: Colors.white,
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.business_center),
            label: "My Deployments",
          ),
          NavigationDestination(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
