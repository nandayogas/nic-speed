import 'dart:io';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:path_provider/path_provider.dart';

const _template = '''// Proyek baru NIC SPEED. Tulis kode Anda di sini.
void setup() {
  Serial.begin(115200);
  Serial.println("NIC SPEED READY!");
}

void loop() {
}
''';

/// Penyimpanan proyek lokal. Setiap proyek adalah folder berisi sketch `<id>.ino`
/// dan file pendukung `.h` atau `.cpp`. Backup disimpan di folder `versions/`.
class ProjectStore {
  static final _extraName = RegExp(r'^[A-Za-z][A-Za-z0-9_]*\.(h|cpp)$');

  Future<Directory> _root() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/projects');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<Directory> _dir(String id) async => Directory('${(await _root()).path}/$id');

  /// Nama folder dan sketch hanya memakai huruf, angka, dan garis bawah.
  static String sanitize(String name) {
    final cleaned = name.trim().replaceAll(RegExp(r'[^A-Za-z0-9_]'), '_');
    return cleaned.isEmpty ? 'proyek' : cleaned;
  }

  static bool isValidExtraName(String name) => _extraName.hasMatch(name);

  Future<List<String>> list() async {
    final ids = (await _root())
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

  /// Daftar file sumber. File sketch utama selalu di urutan pertama.
  Future<List<String>> files(String id) async {
    final dir = await _dir(id);
    final names = dir
        .listSync()
        .whereType<File>()
        .map((f) => f.path.split('/').last)
        .where((n) => n.endsWith('.ino') || n.endsWith('.h') || n.endsWith('.cpp'))
        .toList()
      ..sort();
    names.remove('$id.ino');
    return ['$id.ino', ...names];
  }

  Future<String> read(String id, String name) async {
    final dir = await _dir(id);
    return File('${dir.path}/$name').readAsString();
  }

  Future<void> write(String id, String name, String text) async {
    final dir = await _dir(id);
    await File('${dir.path}/$name').writeAsString(text);
  }

  /// Menambah file .h atau .cpp kosong. Nama yang tidak valid atau sudah ada ditolak.
  Future<void> addFile(String id, String name) async {
    if (!isValidExtraName(name)) {
      throw ArgumentError('Nama file harus seperti config.h atau driver.cpp');
    }
    final dir = await _dir(id);
    final file = File('${dir.path}/$name');
    if (await file.exists()) {
      throw ArgumentError('File $name sudah ada');
    }
    await file.writeAsString('');
  }

  static String _stamp() =>
      DateTime.now().toUtc().toIso8601String().replaceAll(':', '-').split('.').first;

  /// Menyalin semua file sumber ke folder versi baru. Mengembalikan path folder backup.
  Future<String> backupSources(String id) async {
    final dir = await _dir(id);
    final target = Directory('${dir.path}/versions/${_stamp()}');
    await target.create(recursive: true);
    for (final name in await files(id)) {
      await File('${dir.path}/$name').copy('${target.path}/$name');
    }
    return target.path;
  }

  /// Daftar versi backup, terbaru di urutan pertama.
  Future<List<String>> versions(String id) async {
    final dir = await _dir(id);
    final v = Directory('${dir.path}/versions');
    if (!await v.exists()) return [];
    return v
        .listSync()
        .whereType<Directory>()
        .map((d) => d.path.split('/').last)
        .toList()
      ..sort((a, b) => b.compareTo(a));
  }

  /// Memulihkan file sumber dari sebuah versi. Kondisi sekarang dibackup dulu supaya tidak hilang.
  Future<void> restoreVersion(String id, String version) async {
    await backupSources(id);
    final dir = await _dir(id);
    final src = Directory('${dir.path}/versions/$version');
    if (!await src.exists()) {
      throw ArgumentError('Versi $version tidak ditemukan');
    }
    final names = src
        .listSync()
        .whereType<File>()
        .map((f) => f.path.split('/').last)
        .where((n) => n.endsWith('.ino') || n.endsWith('.h') || n.endsWith('.cpp'));
    for (final n in names) {
      await File('${src.path}/$n').copy('${dir.path}/$n');
    }
  }

  /// Path .bin terbaru dari folder versi, atau null jika belum ada.
  Future<String?> latestBin(String id) async {
    final dir = await _dir(id);
    for (final v in await versions(id)) {
      final f = File('${dir.path}/versions/$v/$id.bin');
      if (await f.exists()) return f.path;
    }
    return null;
  }

  /// Menghapus proyek beserta semua file dan backup-nya.
  Future<void> delete(String id) async {
    final dir = await _dir(id);
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  /// Mengganti nama folder dan file sketch utama. Mengembalikan id baru.
  Future<String> rename(String oldId, String newName) async {
    final newId = sanitize(newName);
    if (newId == oldId) return oldId;
    final root = await _root();
    if (await Directory('${root.path}/$newId').exists()) {
      throw ArgumentError('Nama $newId sudah dipakai proyek lain');
    }
    await (await _dir(oldId)).rename('${root.path}/$newId');
    final ino = File('${root.path}/$newId/$oldId.ino');
    if (await ino.exists()) {
      await ino.rename('${root.path}/$newId/$newId.ino');
    }
    return newId;
  }

  /// Mengemas semua file sumber menjadi satu zip. Mengembalikan path zip-nya.
  Future<String> exportZip(String id) async {
    final dir = await _dir(id);
    final archive = Archive();
    for (final name in await files(id)) {
      final bytes = await File('${dir.path}/$name').readAsBytes();
      archive.addFile(ArchiveFile(name, bytes.length, bytes));
    }
    final encoded = ZipEncoder().encode(archive);
    final out = File('${dir.path}/$id-sumber.zip');
    await out.writeAsBytes(encoded ?? <int>[]);
    return out.path;
  }

  /// Menyimpan .bin hasil build ke folder versi terbaru.
  Future<String> saveBin(String id, Uint8List bytes) async {
    final dir = await _dir(id);
    final target = Directory('${dir.path}/versions/${_stamp()}');
    await target.create(recursive: true);
    final file = File('${target.path}/$id.bin');
    await file.writeAsBytes(bytes);
    return file.path;
  }
}
