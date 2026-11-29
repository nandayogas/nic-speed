import 'dart:convert';

/// NIC Communication Protocol v1. Spesifikasi: docs/NCP-v1.md
const int ncpVersion = 1;

class NcpType {
  static const hello = 'HELLO';
  static const helloAck = 'HELLO_ACK';
  static const identify = 'IDENTIFY';
  static const identifyResult = 'IDENTIFY_RESULT';
  static const error = 'ERROR';
}

class NcpException implements Exception {
  final String code;
  final String message;

  NcpException(this.code, this.message);

  @override
  String toString() => '$code: $message';
}

class NcpEnvelope {
  final int v;
  final String type;
  final int id;
  final Map<String, dynamic> payload;

  const NcpEnvelope({
    required this.v,
    required this.type,
    required this.id,
    required this.payload,
  });

  String encode() => jsonEncode({'v': v, 'type': type, 'id': id, 'payload': payload});

  /// Memvalidasi amplop. Balasan ERROR dilempar sebagai NcpException.
  static NcpEnvelope decode(String raw) {
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      throw NcpException('BAD_REQUEST', 'JSON tidak valid');
    }
    if (decoded is! Map<String, dynamic>) {
      throw NcpException('BAD_REQUEST', 'Amplop harus berupa objek');
    }
    final v = decoded['v'];
    final type = decoded['type'];
    final id = decoded['id'];
    final payload = decoded['payload'];
    if (v is! int || type is! String || id is! int || payload is! Map<String, dynamic>) {
      throw NcpException('BAD_REQUEST', 'Field v, type, id, atau payload tidak lengkap');
    }
    if (v != ncpVersion) {
      throw NcpException('UNSUPPORTED_VERSION', 'Versi $v tidak didukung, aplikasi memakai $ncpVersion');
    }
    if (type == NcpType.error) {
      throw NcpException(
        payload['code'] as String? ?? 'INTERNAL',
        payload['message'] as String? ?? 'Galat tidak dijelaskan',
      );
    }
    return NcpEnvelope(v: v, type: type, id: id, payload: payload);
  }
}

class NcpMessages {
  static NcpEnvelope hello(int id, {required String appVersion}) => NcpEnvelope(
        v: ncpVersion,
        type: NcpType.hello,
        id: id,
        payload: {
          'appVersion': appVersion,
          'protocolVersions': [ncpVersion],
        },
      );

  static NcpEnvelope identify(int id) => NcpEnvelope(
        v: ncpVersion,
        type: NcpType.identify,
        id: id,
        payload: const {},
      );
}

/// Identitas controller. Hanya field yang dilaporkan controller yang terisi, sisanya null.
class NcpIdentity {
  final String? manufacturer;
  final String? model;
  final String? hardwareRevision;
  final String? chipFamily;
  final String? firmwareVersion;
  final int? protocolVersion;
  final String? deviceId;
  final List<String> capabilities;

  const NcpIdentity({
    this.manufacturer,
    this.model,
    this.hardwareRevision,
    this.chipFamily,
    this.firmwareVersion,
    this.protocolVersion,
    this.deviceId,
    this.capabilities = const [],
  });

  factory NcpIdentity.fromPayload(Map<String, dynamic> p) {
    String? text(String key) {
      final value = p[key];
      return value is String && value.isNotEmpty ? value : null;
    }

    final caps = p['capabilities'];
    final pv = p['protocolVersion'];
    return NcpIdentity(
      manufacturer: text('manufacturer'),
      model: text('model'),
      hardwareRevision: text('hardwareRevision'),
      chipFamily: text('chipFamily'),
      firmwareVersion: text('firmwareVersion'),
      protocolVersion: pv is int ? pv : null,
      deviceId: text('deviceId'),
      capabilities: caps is List ? caps.whereType<String>().toList() : const [],
    );
  }
}

/// Pengirim pesan mentah. Implementasinya: HTTP untuk Wi-Fi, GATT untuk BLE.
abstract class NcpTransport {
  Future<String> send(String message);
}

/// Klien NCP: handshake lalu baca identitas.
class NcpClient {
  final NcpTransport transport;
  int _nextId = 1;

  NcpClient(this.transport);

  Future<NcpEnvelope> _request(NcpEnvelope request) async {
    final raw = await transport.send(request.encode());
    final response = NcpEnvelope.decode(raw);
    if (response.id != request.id) {
      throw NcpException(
        'BAD_REQUEST',
        'ID balasan (${response.id}) tidak cocok dengan permintaan (${request.id})',
      );
    }
    return response;
  }

  Future<NcpIdentity> identify({String appVersion = '0.1.0'}) async {
    final ack = await _request(NcpMessages.hello(_nextId++, appVersion: appVersion));
    if (ack.type != NcpType.helloAck) {
      throw NcpException('UNKNOWN_TYPE', 'Balasan HELLO tidak dikenal: ${ack.type}');
    }
    final result = await _request(NcpMessages.identify(_nextId++));
    if (result.type != NcpType.identifyResult) {
      throw NcpException('UNKNOWN_TYPE', 'Balasan IDENTIFY tidak dikenal: ${result.type}');
    }
    return NcpIdentity.fromPayload(result.payload);
  }
}

/// Pemecahan pesan untuk BLE. Setiap potongan diawali 1 byte penanda:
/// 0x01 = masih ada lanjutan, 0x00 = potongan terakhir.
class NcpChunker {
  /// [maxWriteLength] adalah muatan maksimal satu penulisan GATT,
  /// yaitu MTU yang dinegosiasikan dikurangi 3 byte header ATT.
  static List<List<int>> split(String message, {required int maxWriteLength}) {
    final size = maxWriteLength - 1;
    if (size < 1) {
      throw ArgumentError('maxWriteLength terlalu kecil');
    }
    final bytes = utf8.encode(message);
    final chunks = <List<int>>[];
    for (var start = 0; start < bytes.length; start += size) {
      final end = (start + size < bytes.length) ? start + size : bytes.length;
      final more = end < bytes.length ? 1 : 0;
      chunks.add([more, ...bytes.sublist(start, end)]);
    }
    if (chunks.isEmpty) {
      chunks.add([0]);
    }
    return chunks;
  }
}

class NcpReassembler {
  final List<int> _buffer = [];

  /// Mengembalikan pesan lengkap saat potongan terakhir diterima, atau null jika masih menunggu.
  String? add(List<int> chunk) {
    if (chunk.isEmpty) {
      throw NcpException('BAD_REQUEST', 'Potongan kosong');
    }
    _buffer.addAll(chunk.skip(1));
    if (chunk.first == 1) {
      return null;
    }
    final message = utf8.decode(_buffer);
    _buffer.clear();
    return message;
  }
}
