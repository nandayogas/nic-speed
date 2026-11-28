import 'package:flutter/material.dart';
import '../core/navigation/nav_items.dart';
import '../core/connection/connection_status.dart';
import '../features/placeholder/stage_placeholder.dart';
import '../core/theme/nic_colors.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final page = StagePlaceholder(item: navItems[_selected]);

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
            const _StatusBar(),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(navItems[_selected].label)),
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
      body: Column(children: [banner, Expanded(child: page), const _StatusBar()]),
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
  const _StatusBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: NicColors.border)),
        color: NicColors.charcoal,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Wrap(
        spacing: 16,
        runSpacing: 4,
        children: [
          for (final t in initialTransports)
            Text(
              '${t.label}: ${_stateLabel(t.state)} (${t.note})',
              style: Theme.of(context).textTheme.labelSmall,
            ),
        ],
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
