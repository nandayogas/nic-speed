import 'package:flutter_test/flutter_test.dart';
import 'package:nic_speed/core/ncp/ncp_protocol.dart';

void main() {
  group('amplop NCP', () {
    test('encode lalu decode menghasilkan isi yang sama', () {
      final decoded = NcpEnvelope.decode(NcpMessages.identify(7).encode());
      expect(decoded.v, ncpVersion);
      expect(decoded.type, NcpType.identify);
      expect(decoded.id, 7);
    });

    test('versi yang tidak didukung ditolak', () {
      expect(
        () => NcpEnvelope.decode('{"v":2,"type":"HELLO","id":1,"payload":{}}'),
        throwsA(isA<NcpException>().having((e) => e.code, 'code', 'UNSUPPORTED_VERSION')),
      );
    });

    test('balasan ERROR dilempar sebagai NcpException', () {
      expect(
        () => NcpEnvelope.decode(
          '{"v":1,"type":"ERROR","id":1,"payload":{"code":"UNKNOWN_TYPE","message":"tidak dikenal"}}',
        ),
        throwsA(isA<NcpException>().having((e) => e.code, 'code', 'UNKNOWN_TYPE')),
      );
    });

    test('JSON rusak ditolak', () {
      expect(
        () => NcpEnvelope.decode('{bukan json'),
        throwsA(isA<NcpException>().having((e) => e.code, 'code', 'BAD_REQUEST')),
      );
    });
  });

  group('identitas', () {
    test('field yang tidak dilaporkan bernilai null', () {
      final id = NcpIdentity.fromPayload({'chipFamily': 'ESP32', 'firmwareVersion': '1.2.0'});
      expect(id.chipFamily, 'ESP32');
      expect(id.firmwareVersion, '1.2.0');
      expect(id.manufacturer, isNull);
      expect(id.model, isNull);
      expect(id.deviceId, isNull);
      expect(id.capabilities, isEmpty);
    });

    test('field dengan tipe salah diabaikan', () {
      final id = NcpIdentity.fromPayload({'manufacturer': 123, 'protocolVersion': 'satu'});
      expect(id.manufacturer, isNull);
      expect(id.protocolVersion, isNull);
    });
  });

  group('chunking BLE', () {
    test('pesan panjang dipecah lalu disusun kembali', () {
      final message = 'NCP ' * 300;
      final chunks = NcpChunker.split(message, maxWriteLength: 20);
      expect(chunks.length, greaterThan(1));
      expect(chunks.every((c) => c.length <= 20), isTrue);
      expect(chunks.last.first, 0);

      final reassembler = NcpReassembler();
      String? result;
      for (final chunk in chunks) {
        result = reassembler.add(chunk);
      }
      expect(result, message);
    });

    test('pesan pendek menjadi satu potongan', () {
      final chunks = NcpChunker.split('{}', maxWriteLength: 20);
      expect(chunks.length, 1);
      expect(NcpReassembler().add(chunks.first), '{}');
    });
  });
}
