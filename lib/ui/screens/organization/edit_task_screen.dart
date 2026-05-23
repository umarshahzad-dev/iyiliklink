import 'package:flutter/material.dart';
import '../../../data/models/task_model.dart';
import '../../../data/services/database_service.dart';

class EditTaskScreen extends StatefulWidget {
  final TaskModel task;
  const EditTaskScreen({super.key, required this.task});

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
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
      await DatabaseService().updateExistingTask(widget.task.id, {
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
          content: Text("Mutation failure state: ${e.toString()}"),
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
                  textInputAction: TextInputAction.next,
                  enabled: !_isProcessing,
                  decoration: const InputDecoration(
                    labelText: "Mission Title Mapping",
                    prefixIcon: Icon(Icons.assignment_outlined),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? "Field parameter required values missing metric calculations."
                      : null,
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _cityController,
                  textInputAction: TextInputAction.next,
                  enabled: !_isProcessing,
                  decoration: const InputDecoration(
                    labelText: "Target Operation Center City",
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? "Location target configuration elements parameters required values missing."
                      : null,
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 5,
                  textInputAction: TextInputAction.done,
                  enabled: !_isProcessing,
                  decoration: const InputDecoration(
                    labelText: "Mission Description",
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 80.0),
                      child: Icon(Icons.description_outlined),
                    ),
                  ),
                  onFieldSubmitted: (_) => _executeUpdatePipeline(),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? "Narrative requirement configurations cannot skip evaluation loops."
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
