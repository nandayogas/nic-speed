import 'package:flutter/material.dart';
import 'core/firmware/studio_theme.dart';
import 'features/firmware/firmware_studio_screen.dart';

void main() {
  runApp(const FirmwareStudioApp());
}

class FirmwareStudioApp extends StatelessWidget {
  const FirmwareStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NIC Firmware Studio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: StudioColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: StudioColors.cyan,
          onPrimary: StudioColors.bg,
          surface: StudioColors.panel,
          onSurface: StudioColors.text,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: StudioColors.bg,
          foregroundColor: StudioColors.text,
          elevation: 0,
        ),
      ),
      home: const FirmwareStudioScreen(),
    );
  }
}
