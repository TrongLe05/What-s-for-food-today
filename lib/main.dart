import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController();
  await controller.initialize();
  runApp(HomNayAnGiApp(controller: controller));
}

class HomNayAnGiApp extends StatelessWidget {
  const HomNayAnGiApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hôm Nay Ăn Gì?',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildTheme(),
      home: HomeShell(controller: controller),
    );
  }
}
