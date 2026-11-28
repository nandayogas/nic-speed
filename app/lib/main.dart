import 'package:flutter/material.dart';
import 'core/api/api_client.dart';
import 'core/theme/app_theme.dart';
import 'core/transport/connection_hub.dart';
import 'features/auth/login_screen.dart';
import 'shell/app_shell.dart';

void main() {
  runApp(const NicSpeedApp());
}

class NicSpeedApp extends StatefulWidget {
  const NicSpeedApp({super.key});

  @override
  State<NicSpeedApp> createState() => _NicSpeedAppState();
}

class _NicSpeedAppState extends State<NicSpeedApp> {
  final ApiClient _api = ApiClient();
  final ConnectionHub _hub = ConnectionHub();
  bool _loggedIn = false;

  void _onLoggedIn() => setState(() => _loggedIn = true);

  void _onLogout() {
    _api.logout();
    setState(() => _loggedIn = false);
  }

  @override
  void dispose() {
    _hub.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NIC SPEED',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: _loggedIn
          ? AppShell(api: _api, hub: _hub, onLogout: _onLogout)
          : LoginScreen(api: _api, onLoggedIn: _onLoggedIn),
    );
  }
}
