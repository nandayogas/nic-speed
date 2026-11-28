import 'package:flutter/foundation.dart';
import '../connection/connection_status.dart';
import 'ble_manager.dart';
import 'wifi_manager.dart';

/// Pusat status koneksi. Status bar membaca dari sini.
class ConnectionHub extends ChangeNotifier {
  final BleManager ble = BleManager();
  final WifiManager wifi = WifiManager();

  ConnectionHub() {
    ble.addListener(notifyListeners);
    wifi.addListener(notifyListeners);
  }

  List<TransportStatus> get transports => [
        _bleStatus(),
        _wifiStatus(),
        ...initialTransports.where((t) =>
            t.type == TransportType.usb ||
            t.type == TransportType.canBus ||
            t.type == TransportType.uart),
      ];

  TransportStatus _bleStatus() {
    if (ble.isConnected) {
      return TransportStatus(TransportType.ble, LinkState.connected, 'GATT terhubung');
    }
    if (ble.scanning) {
      return TransportStatus(TransportType.ble, LinkState.scanning, 'Tahap 3');
    }
    if (ble.error != null) {
      return TransportStatus(TransportType.ble, LinkState.error, 'Tahap 3');
    }
    return TransportStatus(TransportType.ble, LinkState.idle, 'Tahap 3');
  }

  TransportStatus _wifiStatus() {
    if (wifi.checking) {
      return TransportStatus(TransportType.wifi, LinkState.connecting, 'Tahap 3');
    }
    if (wifi.reachable == true) {
      return TransportStatus(TransportType.wifi, LinkState.idle, 'terjangkau, belum diidentifikasi');
    }
    if (wifi.reachable == false) {
      return TransportStatus(TransportType.wifi, LinkState.error, 'tidak terjawab');
    }
    return TransportStatus(TransportType.wifi, LinkState.idle, 'Tahap 3');
  }

  @override
  void dispose() {
    ble.removeListener(notifyListeners);
    wifi.removeListener(notifyListeners);
    ble.dispose();
    wifi.dispose();
    super.dispose();
  }
}
