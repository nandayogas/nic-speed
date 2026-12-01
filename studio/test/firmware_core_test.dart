import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:nic_firmware_studio/core/firmware/bin_validator.dart';
import 'package:nic_firmware_studio/core/firmware/source_check.dart';

void main() {
  group('validasi .bin ESP8266', () {
    test('file terlalu kecil ditolak', () {
      expect(validateEsp8266Bin(Uint8List(8)).valid, isFalse);
    });

    test('magic byte salah ditolak', () {
      final bytes = Uint8List(64);
      bytes[0] = 0x00;
      bytes[1] = 1;
      expect(validateEsp8266Bin(bytes).valid, isFalse);
    });

    test('header dan ukuran valid diterima', () {
      final bytes = Uint8List(4096);
      bytes[0] = 0xE9;
      bytes[1] = 3;
      final check = validateEsp8266Bin(bytes);
      expect(check.valid, isTrue);
      expect(check.segments, 3);
    });

    test('ukuran di atas 1024 KB ditolak', () {
      final bytes = Uint8List(kEsp8266MaxAppBytes + 1);
      bytes[0] = 0xE9;
      bytes[1] = 1;
      expect(validateEsp8266Bin(bytes).valid, isFalse);
    });
  });

  group('pemeriksaan sumber', () {
    test('kode sederhana yang lengkap lolos', () {
      const src = 'void setup() {}\nvoid loop() {}\n';
      expect(checkSource(src), isEmpty);
    });

    test('kurung tidak seimbang terdeteksi', () {
      const src = 'void setup() {\nvoid loop() {}\n';
      expect(checkSource(src).any((i) => i.message.contains('belum ditutup')), isTrue);
    });

    test('setup() wajib di file utama, tidak di file header', () {
      expect(checkSource('int x = 1;', isMainSketch: false), isEmpty);
      expect(checkSource('int x = 1;').isNotEmpty, isTrue);
    });
  });
}
