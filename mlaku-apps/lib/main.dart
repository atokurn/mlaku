import 'package:flutter/material.dart';

import 'screens/app_shell.dart';
import 'services/move_notification_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MoveNotificationService.instance.initialize();
  runApp(const FreelancerTimeGuardApp());
}

class FreelancerTimeGuardApp extends StatelessWidget {
  const FreelancerTimeGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mlaku',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const AppShell(),
    );
  }
}
