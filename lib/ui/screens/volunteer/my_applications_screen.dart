import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/application_model.dart';
import '../../../data/models/task_model.dart';
import '../../../data/services/database_service.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/empty_state.dart';

class MyApplicationsScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final user = context.watch<AppAuthProvider>().currentUser!;
    final db = DatabaseService();

    return StreamBuilder<List<ApplicationModel>>(
      stream: db.streamVolunteerApplications(user.uid),
      builder: (context, snapshot) {
        // Log query errors safely to track missing parameters or index configurations
        if (snapshot.hasError) {
          debugPrint("VOLUNTEER APP STREAM ERROR: ${snapshot.error}");
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                "Database connection drop: ${snapshot.error}",
                textAlign: TextAlign.center,
              ),
            ),
          );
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
              future: db.fetchSingleTask(app.taskId),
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
