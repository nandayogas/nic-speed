import 'dart:io';
import 'package:path_provider/path_provider.dart';

const _template = '''// Proyek baru NIC SPEED. Tulis kode Anda di sini.
void setup() {
  Serial.begin(115200);
  Serial.println("NIC SPEED READY!");
}

void loop() {
}
''';

/// Penyimpanan proyek lokal. Setiap proyek adalah folder dengan satu sketch `<id>.ino`.
class ProjectStore {
  Future<Directory> _root() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/projects');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Nama folder dan sketch harus cocok, dan hanya memakai huruf, angka, dan garis bawah.
  static String sanitize(String name) {
    final cleaned = name.trim().replaceAll(RegExp(r'[^A-Za-z0-9_]'), '_');
    return cleaned.isEmpty ? 'proyek' : cleaned;
  }

  Future<List<String>> list() async {
    final root = await _root();
    final ids = root
        .listSync()
        .whereType<Directory>()
        .map((d) => d.path.split('/').last)
        .toList()
      ..sort();
    return ids;
  }

  Future<String> create(String name) async {
    final root = await _root();
    var id = sanitize(name);
    var n = 2;
    while (await Directory('${root.path}/$id').exists()) {
      id = '${sanitize(name)}_$n';
      n++;
    }
    final dir = Directory('${root.path}/$id');
    await dir.create();
    await File('${dir.path}/$id.ino').writeAsString(_template);
    return id;
  }

  Future<String> read(String id) async {
    final root = await _root();
    return File('${root.path}/$id/$id.ino').readAsString();
  }

  Future<void> write(String id, String text) async {
    final root = await _root();
    await File('${root.path}/$id/$id.ino').writeAsString(text);
  }
}
