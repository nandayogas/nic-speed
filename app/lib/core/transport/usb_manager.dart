import 'package:flutter/foundation.dart';
import 'package:usb_serial/usb_serial.dart';
import '../ncp/ncp_protocol.dart';
import '../ncp/usb_ncp_transport.dart';

/// Manajer USB serial: cari perangkat, buka port, dan identifikasi NCP.
class UsbManager extends ChangeNotifier {
  List<UsbDevice> _devices = [];
  UsbDevice? _device;
  UsbNcpTransport? _transport;
  NcpIdentity? _identity;
  bool _busy = false;
  String? _error;

  List<UsbDevice> get devices => List.unmodifiable(_devices);
  UsbDevice? get device => _device;
  bool get isConnected => _transport != null;
  NcpIdentity? get identity => _identity;
  bool get busy => _busy;
  String? get error => _error;

  Future<void> refresh() async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      _devices = await UsbSerial.listDevices();
    } catch (e) {
      _error = 'Gagal membaca daftar USB: $e';
    }
    _busy = false;
    notifyListeners();
  }

  Future<void> connect(UsbDevice device) async {
    if (_busy) return;
    await _closeTransport();
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      _transport = await UsbNcpTransport.open(device);
      _device = device;
    } on NcpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Gagal membuka USB: $e';
    }
    _busy = false;
    notifyListeners();
  }

  Future<void> disconnect() async {
    await _closeTransport();
    notifyListeners();
  }

  Future<void> identify() async {
    final transport = _transport;
    if (transport == null) return;
    _busy = true;
    _error = null;
    _identity = null;
    notifyListeners();
    try {
      _identity = await NcpClient(transport).identify();
    } on NcpException catch (e) {
      _error = 'Identifikasi gagal: ${e.code} (${e.message})';
    } catch (e) {
      _error = 'Identifikasi gagal: $e';
    }
    _busy = false;
    notifyListeners();
  }

  Future<void> _closeTransport() async {
    final transport = _transport;
    _transport = null;
    _device = null;
    _identity = null;
    if (transport != null) {
      await transport.close();
    }
  }

  @override
  void dispose() {
    _closeTransport();
    super.dispose();
  }
}
