import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/app_providers.dart';
import '../volunteer/volunteer_main_screen.dart';
import '../organization/org_main_screen.dart';
import 'login_screen.dart';

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stack) =>
          Scaffold(body: Center(child: Text('Auth Error: $error'))),
      data: (user) {
        if (user == null) return const LoginScreen();

        final userModelState = ref.watch(userModelProvider(user.uid));

        return userModelState.when(
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (error, stack) =>
              Scaffold(body: Center(child: Text('Data Error: $error'))),
          data: (userModel) {
            if (userModel == null) {
              return const Scaffold(
                body: Center(child: Text('User profile not found.')),
              );
            }

            if (userModel.role == 'Volunteer') {
              return const VolunteerMainScreen();
            } else {
              return const OrganizationMainScreen();
            }
          },
        );
      },
    );
  }
}
