import 'package:flutter/material.dart';
import '../core/api/api_client.dart';
import '../core/theme/nic_colors.dart';
import '../core/transport/connection_hub.dart';
import '../core/transport/link_helpers.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/devices/device_hub_screen.dart';
import '../features/live/live_monitor_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/tuning/tuning_hub_screen.dart';

class AppShell extends StatefulWidget {
  final ApiClient api;
  final ConnectionHub hub;
  final VoidCallback onLogout;

  const AppShell({super.key, required this.api, required this.hub, required this.onLogout});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _titles = ['Dashboard', 'Tuning', 'Live Data', 'Koneksi', 'Pengaturan'];

  void _open(int index) => setState(() => _index = index);

  Widget _page() => switch (_index) {
        0 => DashboardScreen(api: widget.api, hub: widget.hub, onOpen: _open),
        1 => TuningHubScreen(api: widget.api),
        2 => LiveMonitorScreen(api: widget.api),
        3 => DeviceHubScreen(api: widget.api, hub: widget.hub),
        _ => SettingsScreen(hub: widget.hub, onLogout: widget.onLogout),
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: _ConnectionDot(hub: widget.hub),
          ),
        ],
      ),
      body: Column(
        children: [
          _SimulationBanner(hub: widget.hub),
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

class _ConnectionDot extends StatelessWidget {
  final ConnectionHub hub;

  const _ConnectionDot({required this.hub});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: hub,
      builder: (context, _) {
        final on = anyLinkConnected(hub);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: on ? NicColors.racingLime : NicColors.mutedGrey,
              ),
            ),
            const SizedBox(width: 6),
            Text(on ? 'Terhubung' : 'Offline', style: Theme.of(context).textTheme.labelSmall),
          ],
        );
      },
    );
  }
}

class _SimulationBanner extends StatelessWidget {
  final ConnectionHub hub;

  const _SimulationBanner({required this.hub});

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
            'DEMO / SIMULATION MODE  ·  Tidak ada controller terhubung',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: NicColors.warning),
          ),
        );
      },
    );
  }
}
