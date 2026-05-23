import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_theme.dart';
import 'providers/theme_provider.dart';
import 'ui/screens/auth/auth_wrapper.dart';

class IyilikLinkApp extends StatelessWidget {
  const IyilikLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Dynamically rebind style generation pipelines upon reactive notifications
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: 'İyilikLink',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.currentThemeMode,
      home: const AuthWrapper(),
    );
  }
}
