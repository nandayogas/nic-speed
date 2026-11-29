import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../ncp/ncp_ble_transport.dart';
import '../ncp/ncp_protocol.dart';

/// Manajer BLE: pindai, hubungkan GATT, baca layanan, dan identifikasi NCP.
class BleManager extends ChangeNotifier {
  final List<ScanResult> _results = [];
  List<BluetoothService> _services = [];
  bool _scanning = false;
  bool _busy = false;
  bool _linked = false;
  BluetoothDevice? _device;
  NcpIdentity? _identity;
  String? _error;
  StreamSubscription<List<ScanResult>>? _scanSub;
  StreamSubscription<BluetoothConnectionState>? _connSub;

  List<ScanResult> get results => List.unmodifiable(_results);
  List<BluetoothService> get services => List.unmodifiable(_services);
  bool get scanning => _scanning;
  bool get busy => _busy;
  bool get isConnected => _linked && _device != null;
  BluetoothDevice? get connected => isConnected ? _device : null;
  NcpIdentity? get identity => _identity;
  String? get error => _error;

  void _fail(String message) {
    _error = message;
    notifyListeners();
  }

  Future<void> startScan() async {
    _error = null;
    final granted = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request().then((m) => m.values.every((s) => s.isGranted));
    if (!granted) {
      _fail('Izin Bluetooth dan lokasi ditolak. Aktifkan lewat pengaturan aplikasi.');
      return;
    }
    if (!await FlutterBluePlus.isSupported) {
      _fail('Perangkat ini tidak mendukung Bluetooth LE.');
      return;
    }
    final adapter = await FlutterBluePlus.adapterState.first;
    if (adapter != BluetoothAdapterState.on) {
      _fail('Bluetooth belum aktif.');
      return;
    }

    _results.clear();
    _scanning = true;
    notifyListeners();
    await _scanSub?.cancel();
    _scanSub = FlutterBluePlus.onScanResults.listen((list) {
      _results
        ..clear()
        ..addAll(list);
      notifyListeners();
    });
    try {
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 10));
    } catch (e) {
      _error = 'Pemindaian gagal: $e';
    } finally {
      _scanning = false;
      notifyListeners();
    }
  }

  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
    _scanning = false;
    notifyListeners();
  }

  Future<void> connect(BluetoothDevice device) async {
    if (_busy) return;
    _busy = true;
    _error = null;
    _identity = null;
    if (_scanning) {
      await FlutterBluePlus.stopScan();
      _scanning = false;
    }
    notifyListeners();

    await _connSub?.cancel();
    _connSub = device.connectionState.listen((s) {
      if (s == BluetoothConnectionState.disconnected) {
        _linked = false;
        _services = [];
        _identity = null;
        notifyListeners();
      }
    });
    try {
      await device.connect(timeout: const Duration(seconds: 15));
      _device = device;
      _linked = true;
    } catch (e) {
      _linked = false;
      _device = null;
      _error = 'Gagal terhubung: $e';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> disconnect() async {
    final d = _device;
    if (d == null) return;
    _busy = true;
    notifyListeners();
    try {
      await d.disconnect();
    } catch (e) {
      _error = 'Gagal memutus: $e';
    }
    _linked = false;
    _device = null;
    _services = [];
    _identity = null;
    _busy = false;
    notifyListeners();
  }

  Future<void> discoverServices() async {
    final d = _device;
    if (d == null || !_linked) return;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      _services = await d.discoverServices();
    } catch (e) {
      _error = 'Gagal membaca layanan: $e';
    }
    _busy = false;
    notifyListeners();
  }

  /// Handshake NCP lewat GATT lalu membaca identitas controller.
  Future<void> identify() async {
    final d = _device;
    if (d == null || !_linked) return;
    _busy = true;
    _error = null;
    _identity = null;
    notifyListeners();
    BleNcpTransport? transport;
    try {
      transport = await BleNcpTransport.open(d);
      _identity = await NcpClient(transport).identify();
    } on NcpException catch (e) {
      _error = 'Identifikasi gagal: ${e.code} (${e.message})';
    } catch (e) {
      _error = 'Identifikasi gagal: $e';
    } finally {
      await transport?.close();
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _scanSub?.cancel();
    _connSub?.cancel();
    super.dispose();
  }
}
