import 'package:http/http.dart' as http;
import 'ncp_protocol.dart';

/// Transport NCP lewat HTTP untuk koneksi Wi-Fi lokal.
/// Endpoint: POST /ncp/v1/message. Alamat diisi pengguna.
class HttpNcpTransport implements NcpTransport {
  final Uri endpoint;
  final http.Client _client;

  HttpNcpTransport(this.endpoint, {http.Client? client}) : _client = client ?? http.Client();

  @override
  Future<String> send(String message) async {
    final response = await _client
        .post(endpoint, headers: {'Content-Type': 'application/json'}, body: message)
        .timeout(const Duration(seconds: 5));
    if (response.statusCode != 200) {
      throw NcpException('HTTP_${response.statusCode}', 'Controller menjawab status ${response.statusCode}');
    }
    return response.body;
  }
}
