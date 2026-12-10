import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/task_model.dart';
import '../../../data/models/application_model.dart';
import '../../../providers/app_providers.dart';

class VolunteerTaskDetailScreen extends ConsumerStatefulWidget {
  final TaskModel task;
  const VolunteerTaskDetailScreen({super.key, required this.task});

  @override
  ConsumerState<VolunteerTaskDetailScreen> createState() =>
      _VolunteerTaskDetailScreenState();
}

class _VolunteerTaskDetailScreenState
    extends ConsumerState<VolunteerTaskDetailScreen> {
  bool _isSubmittingAction = false;

  void _executeApplicationSubmission() async {
    if (widget.task.id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Error: Cannot target a task without a valid identification key.",
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmittingAction = true);
    final firebaseUser = ref.read(authStateProvider).value;
    final user = ref.read(userModelProvider(firebaseUser!.uid)).value;

    if (user == null) return;

    final freshApplication = ApplicationModel(
      id: '',
      taskId: widget.task.id,
      volunteerId: user.uid,
      volunteerName: user.name,
      volunteerEmail: user.email,
      status: 'pending',
      appliedAt: DateTime.now(),
    );

    try {
      // Use TaskRepository
      await ref
          .read(taskRepositoryProvider)
          .submitApplication(freshApplication);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Application logged successfully!"),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll("Exception:", "")),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmittingAction = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Task Analysis Details")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.task.title,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.business, size: 18, color: Colors.grey),
                const SizedBox(width: 6),
                Text(
                  widget.task.orgName,
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const Spacer(),
                Chip(
                  label: Text(widget.task.city),
                  avatar: const Icon(Icons.location_on, size: 14),
                ),
              ],
            ),
            const Divider(height: 32),
            const Text(
              "Description & Requirements",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  widget.task.description,
                  style: const TextStyle(fontSize: 15, height: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isSubmittingAction
                  ? null
                  : _executeApplicationSubmission,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B5E20),
                foregroundColor: Colors.white,
              ),
              child: _isSubmittingAction
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text("Apply for assignment position"),
            ),
          ],
        ),
      ),
    );
  }
}
