import 'dart:convert';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:http/http.dart' as http;

const _repo = 'nandayogas/nic-speed';
const _workflow = 'firmware-compile.yml';

/// Token dipegang di memori selama aplikasi terbuka. Tidak pernah ditulis ke disk.
class GitHubSession {
  static String? token;
}

class GitHubBuildException implements Exception {
  final String message;

  GitHubBuildException(this.message);

  @override
  String toString() => message;
}

/// Klien build: mengunggah source, memicu workflow compile, dan mengunduh hasil .bin.
class GitHubBuildClient {
  final String token;
  final http.Client _http;

  GitHubBuildClient(this.token, {http.Client? client}) : _http = client ?? http.Client();

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $token',
        'Accept': 'application/vnd.github+json',
        'X-GitHub-Api-Version': '2022-11-28',
      };

  Uri _api(String path) => Uri.parse('https://api.github.com/repos/$_repo$path');

  /// Membuat atau memperbarui satu file di repo.
  Future<void> putFile(String path, String text, String message) async {
    String? sha;
    final current = await _http.get(_api('/contents/$path'), headers: _headers);
    if (current.statusCode == 200) {
      sha = (jsonDecode(current.body) as Map<String, dynamic>)['sha'] as String?;
    } else if (current.statusCode != 404) {
      throw GitHubBuildException('Gagal membaca $path (${current.statusCode})');
    }
    final body = {
      'message': message,
      'content': base64Encode(utf8.encode(text)),
      if (sha != null) 'sha': sha,
    };
    final res = await _http.put(_api('/contents/$path'), headers: _headers, body: jsonEncode(body));
    if (res.statusCode >= 300) {
      throw GitHubBuildException('Gagal mengunggah $path (${res.statusCode})');
    }
  }

  /// Memicu workflow compile untuk folder proyek tertentu.
  Future<void> dispatch(String projectPath) async {
    final res = await _http.post(
      _api('/actions/workflows/$_workflow/dispatches'),
      headers: _headers,
      body: jsonEncode({
        'ref': 'main',
        'inputs': {'project': projectPath},
      }),
    );
    if (res.statusCode != 204) {
      throw GitHubBuildException('Gagal memulai build (${res.statusCode})');
    }
  }

  Future<Map<String, dynamic>?> _latestRun() async {
    final res = await _http.get(_api('/actions/workflows/$_workflow/runs?per_page=1'), headers: _headers);
    if (res.statusCode != 200) {
      throw GitHubBuildException('Gagal membaca status build (${res.statusCode})');
    }
    final runs = (jsonDecode(res.body) as Map<String, dynamic>)['workflow_runs'] as List;
    return runs.isEmpty ? null : runs.first as Map<String, dynamic>;
  }

  /// Menunggu run yang dibuat setelah [after] sampai selesai. Mengembalikan id run jika berhasil.
  Future<int> waitForRun({required DateTime after, void Function(String status)? onStatus}) async {
    final deadline = DateTime.now().add(const Duration(minutes: 15));
    while (DateTime.now().isBefore(deadline)) {
      final run = await _latestRun();
      if (run != null) {
        final created = DateTime.tryParse(run['created_at'] as String? ?? '');
        if (created != null && created.isAfter(after.subtract(const Duration(seconds: 5)))) {
          final status = run['status'] as String?;
          onStatus?.call(status ?? 'menunggu');
          if (status == 'completed') {
            if (run['conclusion'] == 'success') return run['id'] as int;
            throw GitHubBuildException('Compile gagal. Lihat log di tab Actions.');
          }
        }
      }
      await Future<void>.delayed(const Duration(seconds: 10));
    }
    throw GitHubBuildException('Waktu tunggu compile habis.');
  }

  /// Mengunduh file .bin dari artifact sebuah run.
  Future<Uint8List> downloadBin(int runId) async {
    final list = await _http.get(_api('/actions/runs/$runId/artifacts'), headers: _headers);
    if (list.statusCode != 200) {
      throw GitHubBuildException('Gagal membaca artifact (${list.statusCode})');
    }
    final artifacts = (jsonDecode(list.body) as Map<String, dynamic>)['artifacts'] as List;
    if (artifacts.isEmpty) {
      throw GitHubBuildException('Artifact belum tersedia');
    }
    final url = (artifacts.first as Map<String, dynamic>)['archive_download_url'] as String;
    final zipRes = await _http.get(Uri.parse(url), headers: _headers);
    if (zipRes.statusCode != 200) {
      throw GitHubBuildException('Gagal mengunduh artifact (${zipRes.statusCode})');
    }
    final archive = ZipDecoder().decodeBytes(zipRes.bodyBytes);
    for (final f in archive) {
      if (f.isFile && f.name.endsWith('.bin')) {
        return Uint8List.fromList(f.content as List<int>);
      }
    }
    throw GitHubBuildException('File .bin tidak ada di artifact');
  }
}
