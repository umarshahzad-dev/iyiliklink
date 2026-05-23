import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/task_model.dart';
import '../../../data/services/database_service.dart';
import '../../../providers/auth_provider.dart';

class CreateTaskScreen extends StatefulWidget {
  const CreateTaskScreen({super.key});

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _cityController = TextEditingController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _executeTaskCreationPipeline() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isProcessing = true);
    final user = context.read<AppAuthProvider>().currentUser!;

    final task = TaskModel(
      id: '',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      city: _cityController.text.trim(),
      orgId: user.uid,
      orgName: user.name,
      createdAt: DateTime.now(),
    );

    try {
      await DatabaseService().createNewTask(task);
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Processing Error: ${e.toString()}"),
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
          "Deploy New Mission",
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
                  keyboardType: TextInputType.text,
                  enabled: !_isProcessing,
                  decoration: const InputDecoration(
                    labelText: "Mission Summary Title",
                    prefixIcon: Icon(Icons.assignment_outlined),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? "Title field requires standard contextual values parameters."
                      : null,
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _cityController,
                  textInputAction: TextInputAction.next,
                  keyboardType: TextInputType.text,
                  enabled: !_isProcessing,
                  decoration: const InputDecoration(
                    labelText: "Target Deployment Location City",
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? "Location target scope parameters required."
                      : null,
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 5,
                  textInputAction: TextInputAction.done,
                  keyboardType: TextInputType.multiline,
                  enabled: !_isProcessing,
                  decoration: const InputDecoration(
                    labelText: "Detailed Execution Requirements",
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 80.0),
                      child: Icon(Icons.description_outlined),
                    ),
                  ),
                  onFieldSubmitted: (_) => _executeTaskCreationPipeline(),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? "Directives text metrics parameter required values missing."
                      : null,
                ),
                const SizedBox(height: 36),
                FilledButton(
                  onPressed: _isProcessing
                      ? null
                      : _executeTaskCreationPipeline,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFF1B5E20),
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
                          "Publish Deployment Live",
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
