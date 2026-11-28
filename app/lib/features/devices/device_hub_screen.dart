import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/transport/connection_hub.dart';
import 'bluetooth_screen.dart';
import 'device_manager_screen.dart';
import 'wifi_screen.dart';

class DeviceHubScreen extends StatelessWidget {
  final ApiClient api;
  final ConnectionHub hub;

  const DeviceHubScreen({super.key, required this.api, required this.hub});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          TabBar(
            labelColor: NicColors.softWhite,
            unselectedLabelColor: NicColors.mutedGrey,
            indicatorColor: NicColors.racingLime,
            tabs: const [
              Tab(text: 'Simulasi'),
              Tab(text: 'Bluetooth'),
              Tab(text: 'Wi-Fi'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                DeviceManagerScreen(api: api),
                BluetoothScreen(ble: hub.ble),
                WifiScreen(wifi: hub.wifi),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
