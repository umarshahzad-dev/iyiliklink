import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/task_model.dart';
import '../../../providers/app_providers.dart';

class EditTaskScreen extends ConsumerStatefulWidget {
  final TaskModel task;
  const EditTaskScreen({super.key, required this.task});

  @override
  ConsumerState<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends ConsumerState<EditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _cityController;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descriptionController = TextEditingController(
      text: widget.task.description,
    );
    _cityController = TextEditingController(text: widget.task.city);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _executeUpdatePipeline() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isProcessing = true);

    try {
      // Use TaskRepository
      await ref
          .read(taskRepositoryProvider)
          .updateExistingTask(widget.task.id, {
            'title': _titleController.text.trim(),
            'city': _cityController.text.trim(),
            'description': _descriptionController.text.trim(),
          });
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Mutation failure: ${e.toString()}"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Modify Task Metrics",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  enabled: !_isProcessing,
                  decoration: const InputDecoration(
                    labelText: "Mission Title",
                    prefixIcon: Icon(Icons.assignment_outlined),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? "Title required."
                      : null,
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _cityController,
                  enabled: !_isProcessing,
                  decoration: const InputDecoration(
                    labelText: "Target City",
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? "Location required."
                      : null,
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 5,
                  enabled: !_isProcessing,
                  decoration: const InputDecoration(
                    labelText: "Mission Description",
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 80.0),
                      child: Icon(Icons.description_outlined),
                    ),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? "Description required."
                      : null,
                ),
                const SizedBox(height: 36),
                FilledButton(
                  onPressed: _isProcessing ? null : _executeUpdatePipeline,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          "Commit Modifications Safely",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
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
