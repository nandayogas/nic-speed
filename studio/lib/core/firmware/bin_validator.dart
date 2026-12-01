import 'dart:typed_data';

/// Hasil validasi file firmware ESP8266. Hanya memeriksa format, tidak menjalankan apa pun.
class BinCheck {
  final bool valid;
  final String message;
  final int sizeBytes;
  final int segments;

  const BinCheck({
    required this.valid,
    required this.message,
    required this.sizeBytes,
    required this.segments,
  });
}

/// Batas ruang aplikasi untuk flash 4 MB dengan skema OTA umum (1 MB per slot).
const int kEsp8266MaxAppBytes = 1024 * 1024;

/// Header image ESP8266: byte 0 = magic 0xE9, byte 1 = jumlah segmen (1 sampai 16).
BinCheck validateEsp8266Bin(Uint8List bytes) {
  final size = bytes.length;
  if (size < 16) {
    return BinCheck(valid: false, message: 'File terlalu kecil untuk firmware', sizeBytes: size, segments: 0);
  }
  if (bytes[0] != 0xE9) {
    return BinCheck(
      valid: false,
      message: 'Header tidak dikenali. Bukan image ESP8266 (magic 0xE9 tidak ada)',
      sizeBytes: size,
      segments: 0,
    );
  }
  final segments = bytes[1];
  if (segments < 1 || segments > 16) {
    return BinCheck(
      valid: false,
      message: 'Jumlah segmen tidak valid ($segments)',
      sizeBytes: size,
      segments: segments,
    );
  }
  if (size > kEsp8266MaxAppBytes) {
    return BinCheck(
      valid: false,
      message: 'Ukuran ${(size / 1024).round()} KB melebihi ruang aplikasi 1024 KB',
      sizeBytes: size,
      segments: segments,
    );
  }
  return BinCheck(valid: true, message: 'Format valid dan muat di ruang aplikasi', sizeBytes: size, segments: segments);
}
