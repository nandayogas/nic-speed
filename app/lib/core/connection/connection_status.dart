/// Lima jalur koneksi, masing-masing punya manajer dan indikator sendiri.
enum TransportType { ble, wifi, usb, canBus, uart }

enum LinkState { idle, scanning, connecting, connected, error, notImplemented }

class TransportStatus {
  final TransportType type;
  final LinkState state;
  final String note;

  const TransportStatus(this.type, this.state, this.note);

  String get label => switch (type) {
        TransportType.ble => 'BLE',
        TransportType.wifi => 'Wi-Fi',
        TransportType.usb => 'USB',
        TransportType.canBus => 'CAN Bus',
        TransportType.uart => 'UART',
      };
}

/// Status awal. Semua jalur belum terhubung, dan belum ada manajer yang diimplementasikan.
const List<TransportStatus> initialTransports = [
  TransportStatus(TransportType.ble, LinkState.notImplemented, 'Tahap 3'),
  TransportStatus(TransportType.wifi, LinkState.notImplemented, 'Tahap 3'),
  TransportStatus(TransportType.usb, LinkState.notImplemented, 'Tahap 5'),
  TransportStatus(TransportType.canBus, LinkState.notImplemented, 'Tahap 5'),
  TransportStatus(TransportType.uart, LinkState.notImplemented, 'Tahap 5'),
];
