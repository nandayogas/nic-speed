import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'ncp_protocol.dart';

/// UUID layanan NCP v1. Lihat docs/NCP-v1.md bagian 5.2.
const String kNcpServiceUuid = '4e490001-0000-4000-8000-00805f9b34fb';
const String kNcpRxUuid = '4e490002-0000-4000-8000-00805f9b34fb';
const String kNcpTxUuid = '4e490003-0000-4000-8000-00805f9b34fb';

/// Transport NCP lewat GATT: tulis ke RX, terima dari notifikasi TX.
class BleNcpTransport implements NcpTransport {
  final BluetoothCharacteristic _rx;
  final BluetoothCharacteristic _tx;
  final int maxWriteLength;
  final NcpReassembler _reassembler = NcpReassembler();
  Completer<String>? _pending;
  StreamSubscription<List<int>>? _sub;

  BleNcpTransport._(this._rx, this._tx, this.maxWriteLength);

  /// Mencari layanan NCP lalu mengaktifkan notifikasi. Melempar NcpException jika perangkat bukan controller NCP.
  static Future<BleNcpTransport> open(BluetoothDevice device, {int maxWriteLength = 20}) async {
    final services = await device.discoverServices();
    BluetoothService? service;
    for (final s in services) {
      if (s.serviceUuid.str.toLowerCase() == kNcpServiceUuid) {
        service = s;
        break;
      }
    }
    if (service == null) {
      throw NcpException('UNSUPPORTED_DEVICE', 'Layanan NCP tidak ditemukan. Perangkat ini bukan controller NCP.');
    }

    BluetoothCharacteristic? rx;
    BluetoothCharacteristic? tx;
    for (final c in service.characteristics) {
      final id = c.characteristicUuid.str.toLowerCase();
      if (id == kNcpRxUuid) rx = c;
      if (id == kNcpTxUuid) tx = c;
    }
    if (rx == null || tx == null) {
      throw NcpException('UNSUPPORTED_DEVICE', 'Karakteristik RX atau TX NCP tidak ditemukan');
    }

    final transport = BleNcpTransport._(rx, tx, maxWriteLength);
    await tx.setNotifyValue(true);
    transport._sub = tx.onValueReceived.listen(transport._onChunk);
    return transport;
  }

  void _onChunk(List<int> chunk) {
    final pending = _pending;
    try {
      final message = _reassembler.add(chunk);
      if (message != null && pending != null && !pending.isCompleted) {
        pending.complete(message);
      }
    } on NcpException catch (e) {
      if (pending != null && !pending.isCompleted) {
        pending.completeError(e);
      }
    }
  }

  @override
  Future<String> send(String message) async {
    final completer = Completer<String>();
    _pending = completer;
    for (final chunk in NcpChunker.split(message, maxWriteLength: maxWriteLength)) {
      await _rx.write(chunk, withoutResponse: true);
    }
    return completer.future.timeout(const Duration(seconds: 5));
  }

  /// Menghentikan notifikasi. Dipanggil setelah handshake selesai.
  Future<void> close() async {
    await _sub?.cancel();
    _sub = null;
    try {
      await _tx.setNotifyValue(false);
    } catch (_) {
      // Perangkat mungkin sudah putus. Tidak perlu dilaporkan.
    }
  }
}
