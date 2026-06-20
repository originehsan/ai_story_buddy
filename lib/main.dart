import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait — prevents layout breaks on rotation
  AppTheme.lockOrientation();

  runApp(
    // ProviderScope required for Riverpod
    const ProviderScope(
      child: AiStoryBuddyApp(),
    ),
  );
}

class AiStoryBuddyApp extends StatelessWidget {
  const AiStoryBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Story Buddy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const HomeScreen(),
    );
  }
}