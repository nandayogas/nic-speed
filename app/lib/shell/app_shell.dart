import 'package:flutter/material.dart';
import '../core/api/api_client.dart';
import '../core/theme/nic_colors.dart';
import '../core/transport/connection_hub.dart';
import '../core/transport/link_helpers.dart';
import '../core/widgets/nic_ui.dart';
import '../features/auth/login_screen.dart';
import '../features/connection/connection_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/live/live_data_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/tuning/tuning_hub_screen.dart';

/// Shell utama. Aplikasi langsung terbuka di Dashboard tanpa login dan tanpa controller.
class AppShell extends StatefulWidget {
  final ApiClient api;
  final ConnectionHub hub;
  final bool loggedIn;
  final VoidCallback onLoggedIn;
  final VoidCallback onLogout;

  const AppShell({
    super.key,
    required this.api,
    required this.hub,
    required this.loggedIn,
    required this.onLoggedIn,
    required this.onLogout,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _open(int index) => setState(() => _index = index);

  void _signIn() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LoginScreen(
          api: widget.api,
          onLoggedIn: () {
            widget.onLoggedIn();
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  Widget _page() => switch (_index) {
        0 => DashboardScreen(api: widget.api, hub: widget.hub, onOpen: _open),
        1 => TuningHubScreen(api: widget.api),
        2 => LiveDataScreen(api: widget.api),
        3 => ConnectionScreen(hub: widget.hub),
        _ => SettingsScreen(
            hub: widget.hub,
            loggedIn: widget.loggedIn,
            onSignIn: _signIn,
            onLogout: widget.onLogout,
          ),
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const NicWordmark(size: 18),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: _HeaderStatus(hub: widget.hub)),
          ),
        ],
      ),
      body: Column(
        children: [
          _DemoBanner(hub: widget.hub),
          Expanded(child: _page()),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _open,
        backgroundColor: NicColors.charcoal,
        indicatorColor: NicColors.racingLime.withValues(alpha: 0.2),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.speed_outlined), selectedIcon: Icon(Icons.speed), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.build_outlined), selectedIcon: Icon(Icons.build), label: 'Tuning'),
          NavigationDestination(icon: Icon(Icons.show_chart_outlined), selectedIcon: Icon(Icons.show_chart), label: 'Live Data'),
          NavigationDestination(icon: Icon(Icons.wifi_outlined), selectedIcon: Icon(Icons.wifi), label: 'Koneksi'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Pengaturan'),
        ],
      ),
    );
  }
}

class _HeaderStatus extends StatelessWidget {
  final ConnectionHub hub;

  const _HeaderStatus({required this.hub});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: hub,
      builder: (context, _) {
        final connected = anyLinkConnected(hub);
        return NicConnectionPill(
          connected: connected,
          label: connected ? 'Terhubung' : 'Demo',
        );
      },
    );
  }
}

class _DemoBanner extends StatelessWidget {
  final ConnectionHub hub;

  const _DemoBanner({required this.hub});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: hub,
      builder: (context, _) {
        if (anyLinkConnected(hub)) return const SizedBox.shrink();
        return Container(
          width: double.infinity,
          color: NicColors.warning.withValues(alpha: 0.15),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Text(
            'DEMO / SIMULATION MODE  ·  Tidak ada controller. Data yang tampil adalah contoh.',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: NicColors.warning),
          ),
        );
      },
    );
  }
}
