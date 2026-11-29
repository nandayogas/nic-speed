import 'dart:io';
import 'package:flutter/foundation.dart';
import '../ncp/ncp_protocol.dart';
import '../ncp/ncp_wifi_transport.dart';

/// Manajer Wi-Fi: cek jangkauan alamat dan identifikasi NCP lewat HTTP.
class WifiManager extends ChangeNotifier {
  bool _checking = false;
  bool? _reachable;
  String? _message;
  NcpIdentity? _identity;

  bool get checking => _checking;
  bool? get reachable => _reachable;
  String? get message => _message;
  NcpIdentity? get identity => _identity;

  /// Hanya memeriksa apakah port terjawab. Tidak mengklaim perangkat sebagai controller NCP.
  Future<void> check(String host, int port) async {
    _checking = true;
    _message = null;
    _identity = null;
    notifyListeners();
    try {
      final socket = await Socket.connect(host, port, timeout: const Duration(seconds: 5));
      socket.destroy();
      _reachable = true;
      _message = 'Port $port di $host terjawab. Belum diidentifikasi. Tekan Identifikasi NCP untuk memeriksa.';
    } catch (e) {
      _reachable = false;
      _message = 'Tidak terjawab: $e';
    } finally {
      _checking = false;
      notifyListeners();
    }
  }

  /// Handshake NCP lewat HTTP. Berhasil hanya jika controller menjawab dengan protokol NCP yang benar.
  Future<void> identifyNcp(String host, int port) async {
    _checking = true;
    _message = null;
    _identity = null;
    notifyListeners();
    try {
      final endpoint = Uri.parse('http://$host:$port/ncp/v1/message');
      _identity = await NcpClient(HttpNcpTransport(endpoint)).identify();
      _reachable = true;
      _message = 'Identitas berhasil dibaca dari controller.';
    } on NcpException catch (e) {
      _reachable = false;
      _message = 'Identifikasi gagal: ${e.code} (${e.message})';
    } catch (e) {
      _reachable = false;
      _message = 'Tidak terjawab sebagai controller NCP: $e';
    } finally {
      _checking = false;
      notifyListeners();
    }
  }
}
