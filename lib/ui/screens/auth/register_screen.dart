import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/app_providers.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formGlobalKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = 'Volunteer';
  bool _isProcessing = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _executeRegistrationSequence() async {
    if (!_formGlobalKey.currentState!.validate()) return;
    setState(() => _isProcessing = true);

    final authRepo = ref.read(authRepositoryProvider);
    final failureOutcome = await authRepo.registerUserAccount(
      email: _emailController.text,
      password: _passwordController.text,
      name: _nameController.text,
      role: _selectedRole,
    );

    if (!mounted) return;

    if (failureOutcome != null) {
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failureOutcome),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Create Account",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Form(
            key: _formGlobalKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  "Join the Community",
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 28),
                TextFormField(
                  controller: _nameController,
                  enabled: !_isProcessing,
                  decoration: const InputDecoration(
                    labelText: "Full Name or Organization Title",
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? "Field required"
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  enabled: !_isProcessing,
                  decoration: const InputDecoration(
                    labelText: "Email Address",
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (val) => (val == null || !val.contains('@'))
                      ? "Provide valid email"
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  enabled: !_isProcessing,
                  decoration: const InputDecoration(
                    labelText: "Secure Password",
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  validator: (val) => (val == null || val.length < 6)
                      ? "Requires 6 characters"
                      : null,
                ),
                const SizedBox(height: 28),
                Text(
                  "Select Role",
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text("Volunteer"),
                        selected: _selectedRole == 'Volunteer',
                        selectedColor: theme.colorScheme.primary,
                        onSelected: _isProcessing
                            ? null
                            : (selected) {
                                if (selected) {
                                  setState(() => _selectedRole = 'Volunteer');
                                }
                              },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text("Organization"),
                        selected: _selectedRole == 'Organization',
                        selectedColor: theme.colorScheme.primary,
                        onSelected: _isProcessing
                            ? null
                            : (selected) {
                                if (selected) {
                                  setState(
                                    () => _selectedRole = 'Organization',
                                  );
                                }
                              },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 36),
                FilledButton(
                  onPressed: _isProcessing
                      ? null
                      : _executeRegistrationSequence,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isProcessing
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Complete Registration",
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
