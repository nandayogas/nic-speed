import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:usb_serial/usb_serial.dart';
import 'ncp_protocol.dart';

/// Transport NCP lewat USB serial. Satu amplop JSON per baris, diakhiri '\n'.
/// Port dibuka dengan 115200 baud, 8 data bit, 1 stop bit, tanpa paritas.
class UsbNcpTransport implements NcpTransport {
  final UsbPort _port;
  final StringBuffer _buffer = StringBuffer();
  Completer<String>? _pending;
  StreamSubscription<Uint8List>? _sub;

  UsbNcpTransport._(this._port);

  /// Membuka port serial. Melempar NcpException jika perangkat tidak menyediakan port atau izin ditolak.
  static Future<UsbNcpTransport> open(UsbDevice device) async {
    final port = await device.create();
    if (port == null) {
      throw NcpException('USB_NO_PORT', 'Perangkat USB ini tidak menyediakan port serial');
    }
    if (await port.open() != true) {
      throw NcpException('USB_OPEN_FAILED', 'Port gagal dibuka. Pastikan izin akses USB diberikan.');
    }
    await port.setDTR(true);
    await port.setRTS(true);
    await port.setPortParameters(115200, UsbPort.DATABITS_8, UsbPort.STOPBITS_1, UsbPort.PARITY_NONE);

    final stream = port.inputStream as Stream<Uint8List>?;
    if (stream == null) {
      await port.close();
      throw NcpException('USB_NO_STREAM', 'Port tidak menyediakan aliran data');
    }
    final transport = UsbNcpTransport._(port);
    transport._sub = stream.listen(transport._onData);
    return transport;
  }

  void _onData(Uint8List data) {
    _buffer.write(utf8.decode(data, allowMalformed: true));
    final parts = _buffer.toString().split('\n');
    _buffer
      ..clear()
      ..write(parts.removeLast());
    for (final part in parts) {
      final line = part.trim();
      final pending = _pending;
      if (line.isNotEmpty && pending != null && !pending.isCompleted) {
        pending.complete(line);
      }
    }
  }

  @override
  Future<String> send(String message) async {
    final completer = Completer<String>();
    _pending = completer;
    await _port.write(Uint8List.fromList(utf8.encode('$message\n')));
    return completer.future.timeout(const Duration(seconds: 5));
  }

  Future<void> close() async {
    await _sub?.cancel();
    _sub = null;
    await _port.close();
  }
}
