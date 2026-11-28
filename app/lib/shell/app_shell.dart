import 'package:flutter/material.dart';
import '../core/api/api_client.dart';
import '../core/connection/connection_status.dart';
import '../core/navigation/nav_items.dart';
import '../core/theme/nic_colors.dart';
import '../core/transport/connection_hub.dart';
import '../features/config/config_studio_screen.dart';
import '../features/controllers/controller_library_screen.dart';
import '../features/devices/device_hub_screen.dart';
import '../features/diagnostics/diagnostic_center_screen.dart';
import '../features/ignition/ignition_map_screen.dart';
import '../features/live/live_monitor_screen.dart';
import '../features/overview/overview_screen.dart';
import '../features/placeholder/stage_placeholder.dart';

class AppShell extends StatefulWidget {
  final ApiClient api;
  final ConnectionHub hub;
  final VoidCallback onLogout;

  const AppShell({super.key, required this.api, required this.hub, required this.onLogout});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selected = 0;

  Widget _pageFor(int index) => switch (index) {
        0 => OverviewScreen(api: widget.api),
        1 => DeviceHubScreen(api: widget.api, hub: widget.hub),
        2 => ControllerLibraryScreen(api: widget.api),
        3 => LiveMonitorScreen(api: widget.api),
        4 => ConfigStudioScreen(api: widget.api),
        5 => const IgnitionMapScreen(),
        6 => DiagnosticCenterScreen(api: widget.api),
        _ => StagePlaceholder(item: navItems[index]),
      };

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final page = _pageFor(_selected);

    final banner = Container(
      width: double.infinity,
      color: NicColors.warning.withValues(alpha: 0.15),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Text(
        'DEMO / SIMULATION MODE  ·  Tidak ada perangkat terhubung',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: NicColors.warning),
      ),
    );

    if (wide) {
      return Scaffold(
        body: Column(
          children: [
            banner,
            Expanded(
              child: Row(
                children: [
                  NavigationRail(
                    extended: MediaQuery.sizeOf(context).width >= 1280,
                    selectedIndex: _selected,
                    onDestinationSelected: (i) => setState(() => _selected = i),
                    leading: const _Wordmark(),
                    trailing: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: IconButton(
                        tooltip: 'Keluar',
                        icon: const Icon(Icons.logout),
                        onPressed: widget.onLogout,
                      ),
                    ),
                    destinations: [
                      for (final item in navItems)
                        NavigationRailDestination(icon: Icon(item.icon), label: Text(item.label)),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: page),
                ],
              ),
            ),
            _StatusBar(hub: widget.hub),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(navItems[_selected].label),
        actions: [
          IconButton(tooltip: 'Keluar', icon: const Icon(Icons.logout), onPressed: widget.onLogout),
        ],
      ),
      drawer: Drawer(
        backgroundColor: NicColors.charcoal,
        child: SafeArea(
          child: ListView(
            children: [
              const Padding(padding: EdgeInsets.all(16), child: _Wordmark()),
              for (var i = 0; i < navItems.length; i++)
                ListTile(
                  leading: Icon(navItems[i].icon),
                  title: Text(navItems[i].label),
                  selected: i == _selected,
                  selectedColor: NicColors.racingLime,
                  onTap: () {
                    setState(() => _selected = i);
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [banner, Expanded(child: page), _StatusBar(hub: widget.hub)],
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('NIC SPEED',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: NicColors.racingLime)),
          const SizedBox(height: 2),
          Text('PRECISION. PERFORMANCE. CONTROL.', style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  final ConnectionHub hub;

  const _StatusBar({required this.hub});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: NicColors.border)),
        color: NicColors.charcoal,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: ListenableBuilder(
        listenable: hub,
        builder: (context, _) => Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            for (final t in hub.transports)
              Text(
                '${t.label}: ${_stateLabel(t.state)} (${t.note})',
                style: Theme.of(context).textTheme.labelSmall,
              ),
          ],
        ),
      ),
    );
  }

  String _stateLabel(LinkState s) => switch (s) {
        LinkState.idle => 'Siap',
        LinkState.scanning => 'Memindai',
        LinkState.connecting => 'Menghubungkan',
        LinkState.connected => 'Terhubung',
        LinkState.error => 'Galat',
        LinkState.notImplemented => 'Belum diimplementasi',
      };
}
