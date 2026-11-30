import 'package:flutter/material.dart';
import '../../core/firmware/bin_validator.dart';
import '../../core/firmware/code_controller.dart';
import '../../core/firmware/github_build.dart';
import '../../core/firmware/project_store.dart';
import '../../core/firmware/source_check.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/widgets/nic_ui.dart';

/// Daftar proyek firmware. Ketuk proyek untuk membuka editor.
class FirmwareStudioScreen extends StatefulWidget {
  const FirmwareStudioScreen({super.key});

  @override
  State<FirmwareStudioScreen> createState() => _FirmwareStudioScreenState();
}

class _FirmwareStudioScreenState extends State<FirmwareStudioScreen> {
  final _store = ProjectStore();
  List<String> _projects = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await _store.list();
    if (mounted) setState(() => _projects = list);
  }

  Future<void> _create() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _NameDialog(title: 'Proyek baru', hint: 'Nama proyek'),
    );
    if (name == null || name.isEmpty) return;
    final id = await _store.create(name);
    await _load();
    if (mounted) await _open(id);
  }

  Future<void> _open(String id) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => _ProjectEditor(projectId: id, store: _store)),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: NicColors.racingLime,
        foregroundColor: NicColors.graphiteBlack,
        onPressed: _create,
        icon: const Icon(Icons.add),
        label: const Text('Proyek baru'),
      ),
      body: _projects.isEmpty
          ? Center(child: Text('Belum ada proyek.', style: theme.textTheme.bodySmall))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final id in _projects)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: NicTile(
                      icon: Icons.memory,
                      title: id,
                      subtitle: 'ESP8266 · $id.ino',
                      onTap: () => _open(id),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Editor kode dengan pemeriksaan, compile di GitHub, dan preview firmware.
class _ProjectEditor extends StatefulWidget {
  final String projectId;
  final ProjectStore store;

  const _ProjectEditor({required this.projectId, required this.store});

  @override
  State<_ProjectEditor> createState() => _ProjectEditorState();
}

class _ProjectEditorState extends State<_ProjectEditor> {
  final _code = CodeController();
  List<SourceIssue> _issues = [];
  BinCheck? _bin;
  String _status = 'Siap. Periksa kode, lalu compile.';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadCode();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _loadCode() async {
    _code.text = await widget.store.read(widget.projectId);
    if (mounted) setState(() => _issues = checkSource(_code.text));
  }

  Future<void> _save() async {
    await widget.store.write(widget.projectId, _code.text);
    if (mounted) setState(() => _status = 'Tersimpan.');
  }

  void _check() {
    setState(() {
      _issues = checkSource(_code.text);
      _status = _issues.isEmpty ? 'Tidak ada masalah yang terdeteksi.' : 'Ada ${_issues.length} masalah. Perbaiki dulu.';
    });
  }

  Future<String?> _askToken() async {
    return showDialog<String>(
      context: context,
      builder: (_) => const _TokenDialog(),
    );
  }

  Future<void> _compile() async {
    _check();
    if (_issues.isNotEmpty) return;

    final token = GitHubSession.token ?? await _askToken();
    if (token == null || token.isEmpty) return;
    GitHubSession.token = token;

    setState(() {
      _busy = true;
      _bin = null;
      _status = 'Menyimpan dan mengirim source ke GitHub…';
    });
    try {
      await widget.store.write(widget.projectId, _code.text);
      final client = GitHubBuildClient(token);
      final path = 'projects/${widget.projectId}';
      await client.putFile('$path/${widget.projectId}.ino', _code.text, 'Build ${widget.projectId}');
      final started = DateTime.now().toUtc();
      await client.dispatch(path);
      if (mounted) setState(() => _status = 'Compile berjalan di GitHub. Biasanya 2 sampai 4 menit.');

      final runId = await client.waitForRun(
        after: started,
        onStatus: (s) {
          if (mounted) setState(() => _status = 'Status compile: $s');
        },
      );
      if (mounted) setState(() => _status = 'Mengunduh firmware…');
      final bin = await client.downloadBin(runId);
      final check = validateEsp8266Bin(bin);
      if (mounted) {
        setState(() {
          _bin = check;
          _status = check.valid
              ? 'Firmware valid. Upload tetap terkunci sampai ada board untuk diuji.'
              : check.message;
        });
      }
    } on GitHubBuildException catch (e) {
      if (mounted) setState(() => _status = e.message);
    } catch (e) {
      if (mounted) setState(() => _status = 'Gagal: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.projectId),
        actions: [
          IconButton(tooltip: 'Simpan', icon: const Icon(Icons.save_outlined), onPressed: _save),
          IconButton(tooltip: 'Periksa', icon: const Icon(Icons.rule), onPressed: _check),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: NicColors.charcoal,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: NicColors.border),
                ),
                padding: const EdgeInsets.all(10),
                child: TextField(
                  controller: _code,
                  expands: true,
                  maxLines: null,
                  minLines: null,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 13, height: 1.4),
                  decoration: const InputDecoration(border: InputBorder.none),
                  keyboardType: TextInputType.multiline,
                  onChanged: (_) => _check(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (_issues.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: NicColors.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _issues.take(3).map((i) => 'Baris ${i.line}: ${i.message}').join('\n'),
                  style: theme.textTheme.bodySmall?.copyWith(color: NicColors.danger),
                ),
              ),
            if (_bin != null) ...[
              const SizedBox(height: 8),
              NicStatCard(
                icon: _bin!.valid ? Icons.verified_outlined : Icons.error_outline,
                label: 'Firmware .bin',
                value: '${(_bin!.sizeBytes / 1024).toStringAsFixed(1)} KB · ${_bin!.segments} segmen',
                valueColor: _bin!.valid ? NicColors.racingLime : NicColors.danger,
              ),
            ],
            const SizedBox(height: 8),
            Text(_status, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: NicActionButton(
                    icon: Icons.build_outlined,
                    label: _busy ? 'Memproses…' : 'Compile',
                    onPressed: _busy ? null : _compile,
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: NicActionButton(
                    icon: Icons.upload_outlined,
                    label: 'Upload',
                    onPressed: null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Upload dinonaktifkan: belum ada ESP8266 yang diuji. Upload hanya akan aktif setelah validasi lolos, '
              'board teridentifikasi, dan pengguna mengonfirmasi.',
              style: theme.textTheme.labelSmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _TokenDialog extends StatefulWidget {
  const _TokenDialog();

  @override
  State<_TokenDialog> createState() => _TokenDialogState();
}

class _TokenDialogState extends State<_TokenDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Token GitHub'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gunakan fine-grained token yang hanya punya akses ke repo nic-speed, '
            'dengan izin Contents dan Actions. Token hanya disimpan selama aplikasi terbuka.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            obscureText: true,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Token'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

class _NameDialog extends StatefulWidget {
  final String title;
  final String hint;

  const _NameDialog({required this.title, required this.hint});

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(labelText: widget.hint),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Buat'),
        ),
      ],
    );
  }
}
