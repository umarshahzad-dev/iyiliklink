import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/task_model.dart';
import '../../../data/services/database_service.dart';
import '../../../providers/app_providers.dart';
import '../../widgets/task_card.dart';
import '../../widgets/empty_state.dart';
import 'org_task_detail_screen.dart';

class OrganizationTasksScreen extends ConsumerWidget {
  const OrganizationTasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firebaseUser = ref.watch(authStateProvider).value;

    if (firebaseUser == null) {
      return const SizedBox();
    }

    final userModel = ref.watch(userModelProvider(firebaseUser.uid)).value;

    if (userModel == null) {
      return const SizedBox();
    }

    return StreamBuilder<List<TaskModel>>(
      stream: DatabaseService().streamOrganizationTasks(userModel.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const EmptyState(
            displayIcon: Icons.add_task,
            textTitle: "No Operational Targets Deployed",
            textSubtitle:
                "Tap the floating action button below to deploy your initial task profile tracking nodes.",
          );
        }

        final tasks = snapshot.data!;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: _buildMetricSummaryCard(
                      context: context,
                      labelTitle: "Total Missions",
                      countValue: tasks.length.toString(),
                      themeIcon: Icons.assignment_turned_in,
                      backgroundColor: Theme.of(
                        context,
                      ).primaryColor.withValues(alpha: 0.08),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricSummaryCard(
                      context: context,
                      labelTitle: "Active Cities",
                      countValue: tasks
                          .map((t) => t.city.toLowerCase().trim())
                          .toSet()
                          .length
                          .toString(),
                      themeIcon: Icons.location_city,
                      backgroundColor: Colors.blueAccent.withValues(
                        alpha: 0.08,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 88, top: 4),
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  return TaskCard(
                    task: tasks[index],
                    onTapCallback: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            OrganizationTaskDetailScreen(task: tasks[index]),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMetricSummaryCard({
    required BuildContext context,
    required String labelTitle,
    required String countValue,
    required IconData themeIcon,
    required Color backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Icon(themeIcon, color: Theme.of(context).primaryColor, size: 24),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                countValue,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              Text(
                labelTitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
