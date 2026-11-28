import 'dart:io';
import 'package:flutter/foundation.dart';

/// Manajer Wi-Fi tahap awal: hanya memeriksa apakah alamat dan port terjawab.
/// Perangkat belum diidentifikasi karena itu membutuhkan protokol NCP (Tahap 4).
class WifiManager extends ChangeNotifier {
  bool _checking = false;
  bool? _reachable;
  String? _message;

  bool get checking => _checking;
  bool? get reachable => _reachable;
  String? get message => _message;

  Future<void> check(String host, int port) async {
    _checking = true;
    _message = null;
    notifyListeners();
    try {
      final socket = await Socket.connect(host, port, timeout: const Duration(seconds: 5));
      socket.destroy();
      _reachable = true;
      _message = 'Port $port di $host terjawab. Perangkat belum diidentifikasi, '
          'karena pembacaan identitas menunggu protokol NCP (Tahap 4).';
    } catch (e) {
      _reachable = false;
      _message = 'Tidak terjawab: $e';
    } finally {
      _checking = false;
      notifyListeners();
    }
  }
}
