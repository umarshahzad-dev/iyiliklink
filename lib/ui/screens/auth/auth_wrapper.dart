import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../volunteer/volunteer_main_screen.dart';
import '../organization/org_main_screen.dart';
import 'login_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppAuthProvider>(
      builder: (context, auth, _) {
        // Render explicit, elegant system loading configurations while engine validation steps process
        if (auth.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!auth.isAuthenticated || auth.currentUser == null) {
          return const LoginScreen();
        }

        // Direct, reactive conditional engine swapping containing zero unstable routing parameters
        if (auth.currentUser!.role == 'Volunteer') {
          return const VolunteerMainScreen();
        } else {
          return const OrganizationMainScreen();
        }
      },
    );
  }
}
