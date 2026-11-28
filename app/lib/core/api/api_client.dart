import 'dart:convert';
import 'package:http/http.dart' as http;

const String kApiBase = 'https://nic-speed.vercel.app';

class ApiException implements Exception {
  final String code;
  ApiException(this.code);
  @override
  String toString() => code;
}

class ApiClient {
  String? _token;

  bool get isLoggedIn => _token != null;

  Future<Map<String, dynamic>> _send(String method, String path, {Map<String, dynamic>? body}) async {
    final uri = Uri.parse('$kApiBase$path');
    final headers = {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
    final response = method == 'POST'
        ? await http.post(uri, headers: headers, body: jsonEncode(body ?? {}))
        : await http.get(uri, headers: headers);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 400) {
      throw ApiException(data['error']?.toString() ?? 'http_${response.statusCode}');
    }
    return data;
  }

  Future<void> login(String email, String password) async {
    final data = await _send('POST', '/api/auth/login', body: {'email': email, 'password': password});
    _token = data['token'] as String;
  }

  void logout() => _token = null;

  Future<Map<String, dynamic>> me() => _send('GET', '/api/auth/me');

  Future<List<Map<String, dynamic>>> controllers() async {
    final data = await _send('GET', '/api/controllers');
    return (data['controllers'] as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> devices() async {
    final data = await _send('GET', '/api/devices');
    return (data['devices'] as List).cast<Map<String, dynamic>>();
  }

  Future<void> createSimulatedDevice(String nickname) async {
    await _send('POST', '/api/devices', body: {'nickname': nickname, 'connectionType': 'SIMULATION'});
  }

  Future<List<Map<String, dynamic>>> configs({required String deviceId}) async {
    final data = await _send('GET', '/api/configs?deviceId=$deviceId');
    return (data['profiles'] as List).cast<Map<String, dynamic>>();
  }

  Future<void> createConfig({required String name, required String deviceId}) async {
    await _send('POST', '/api/configs', body: {'name': name, 'deviceId': deviceId, 'payload': {}});
  }

  Future<List<Map<String, dynamic>>> diagnostics() async {
    final data = await _send('GET', '/api/diagnostics');
    return (data['events'] as List).cast<Map<String, dynamic>>();
  }

  Future<void> addDiagnostic({
    required String deviceId,
    required String severity,
    required String code,
    required String message,
  }) async {
    await _send('POST', '/api/diagnostics', body: {
      'deviceId': deviceId,
      'severity': severity,
      'code': code,
      'message': message,
    });
  }

  Future<Map<String, dynamic>> telemetry() => _send('GET', '/api/simulation/telemetry');
}
