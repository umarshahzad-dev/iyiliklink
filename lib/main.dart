import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Added for state sync
import 'app.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/task_feed_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Read hardware disk layout cache before painting the first layout pixel frame
  final prefs = await SharedPreferences.getInstance();
  final bool savedDarkModeSetting =
      prefs.getBool("user_theme_preference_dark") ?? false;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) =>
              ThemeProvider(savedDarkModeSetting), // Injected instantly
        ),
        ChangeNotifierProvider<AppAuthProvider>(
          create: (_) => AppAuthProvider(),
        ),
        ChangeNotifierProvider<TaskFeedProvider>(
          create: (_) => TaskFeedProvider(),
        ),
      ],
      child: const IyilikLinkApp(),
    ),
  );
}
