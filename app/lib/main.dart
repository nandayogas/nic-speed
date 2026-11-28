import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'shell/app_shell.dart';

void main() {
  runApp(const NicSpeedApp());
}

class NicSpeedApp extends StatelessWidget {
  const NicSpeedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NIC SPEED',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: const AppShell(),
    );
  }
}
