import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/application_model.dart';
import '../../../data/models/task_model.dart';
import '../../../providers/app_providers.dart';
import '../../widgets/empty_state.dart';

class MyApplicationsScreen extends ConsumerWidget {
  const MyApplicationsScreen({super.key});

  Color _getStatusTrackingColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.redAccent;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firebaseUser = ref.watch(authStateProvider).value;

    if (firebaseUser == null) {
      return const SizedBox();
    }

    // Use TaskRepository
    final repo = ref.read(taskRepositoryProvider);

    return StreamBuilder<List<ApplicationModel>>(
      stream: repo.streamVolunteerApplications(firebaseUser.uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const EmptyState(
            displayIcon: Icons.assignment_late,
            textTitle: "No Submissions Discovered",
            textSubtitle:
                "Your logged application requests pipeline is currently empty.",
          );
        }

        final items = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final app = items[index];
            return FutureBuilder<TaskModel>(
              future: repo.fetchSingleTask(app.taskId), // Use TaskRepository
              builder: (context, taskSnapshot) {
                if (taskSnapshot.connectionState == ConnectionState.waiting) {
                  return const Card(
                    child: ListTile(
                      title: Text("Syncing application records..."),
                    ),
                  );
                }

                String title = "Deployment Closed/Removed";
                String subtitle = "Organization Unknown";

                if (taskSnapshot.hasData && taskSnapshot.data != null) {
                  title = taskSnapshot.data!.title.isEmpty
                      ? "Untitled Mission"
                      : taskSnapshot.data!.title;
                  subtitle = taskSnapshot.data!.orgName;
                }

                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 16,
                    ),
                    title: Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(subtitle),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusTrackingColor(
                          app.status,
                        ).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        app.status.toUpperCase(),
                        style: TextStyle(
                          color: _getStatusTrackingColor(app.status),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
