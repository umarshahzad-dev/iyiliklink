import 'package:material_ui/material_ui.dart';
import 'task_discover_screen.dart';
import 'my_applications_screen.dart';
import '../shared/profile_screen.dart';

class VolunteerMainScreen extends StatefulWidget {
  const VolunteerMainScreen({super.key});

  @override
  State<VolunteerMainScreen> createState() => _VolunteerMainScreenState();
}

class _VolunteerMainScreenState extends State<VolunteerMainScreen> {
  int _currentIndex = 0;

  final List<Widget> _layoutViews = [
    const TaskDiscoverScreen(),
    const MyApplicationsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentIndex == 0
              ? "Discover Opportunities"
              : _currentIndex == 1
              ? "My Applications"
              : "My Profile Content",
        ),
      ),
      body: IndexedStack(index: _currentIndex, children: _layoutViews),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.explore), label: "Discover"),
          NavigationDestination(
            icon: Icon(Icons.assignment),
            label: "Applications",
          ),
          NavigationDestination(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
