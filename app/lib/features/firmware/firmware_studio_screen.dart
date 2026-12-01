import 'package:flutter/material.dart';
import '../../core/firmware/bin_validator.dart';
import '../../core/firmware/code_controller.dart';
import '../../core/firmware/github_build.dart';
import '../../core/firmware/project_store.dart';
import '../../core/firmware/source_check.dart';
import '../../core/firmware/studio_theme.dart';

/// Daftar proyek firmware.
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
      builder: (_) => const _NameDialog(),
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
      backgroundColor: StudioColors.bg,
      appBar: AppBar(
        backgroundColor: StudioColors.bg,
        title: const StudioLogo(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: StudioColors.cyan,
        foregroundColor: StudioColors.bg,
        onPressed: _create,
        icon: const Icon(Icons.add),
        label: const Text('Proyek baru'),
      ),
      body: _projects.isEmpty
          ? Center(
              child: Text(
                'Belum ada proyek. Tekan Proyek baru untuk memulai.',
                style: theme.textTheme.bodySmall?.copyWith(color: StudioColors.muted),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final id in _projects)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: StudioPanel(
                      child: InkWell(
                        onTap: () => _open(id),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: StudioColors.cyanSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.memory, color: StudioColors.cyan),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(id, style: const TextStyle(color: StudioColors.text, fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 2),
                                  Text('ESP8266 · $id.ino', style: const TextStyle(color: StudioColors.muted, fontSize: 12)),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: StudioColors.muted),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Editor: kode di atas, panel Build Output / Preview / Serial di bawah, dan status bar.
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
  final List<String> _log = [];
  String _status = 'Siap';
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

  String get _time {
    final n = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(n.hour)}:${two(n.minute)}:${two(n.second)}';
  }

  void _addLog(String level, String message) {
    if (!mounted) return;
    setState(() => _log.add('[$_time] [$level] $message'));
  }

  Future<void> _loadCode() async {
    _code.text = await widget.store.read(widget.projectId);
    if (mounted) setState(() => _issues = checkSource(_code.text));
  }

  Future<void> _save() async {
    await widget.store.write(widget.projectId, _code.text);
    _addLog('INFO', 'Proyek tersimpan');
    if (mounted) setState(() => _status = 'Tersimpan');
  }

  void _check() {
    final issues = checkSource(_code.text);
    setState(() {
      _issues = issues;
      _status = issues.isEmpty ? 'Tidak ada masalah sintaks dasar' : 'Ada ${issues.length} masalah';
    });
    for (final i in issues.take(5)) {
      _addLog('WARN', 'Baris ${i.line}: ${i.message}');
    }
    if (issues.isEmpty) _addLog('OK', 'Pemeriksaan sumber lolos');
  }

  Future<String?> _askToken() => showDialog<String>(
        context: context,
        builder: (_) => const _TokenDialog(),
      );

  Future<void> _compile() async {
    _check();
    if (_issues.isNotEmpty) {
      _addLog('ERROR', 'Compile dibatalkan: perbaiki masalah sumber dulu');
      return;
    }
    final token = GitHubSession.token ?? await _askToken();
    if (token == null || token.isEmpty) return;
    GitHubSession.token = token;

    setState(() {
      _busy = true;
      _bin = null;
      _status = 'Mengirim source';
    });
    try {
      await widget.store.write(widget.projectId, _code.text);
      final client = GitHubBuildClient(token);
      final path = 'projects/${widget.projectId}';
      _addLog('INFO', 'Mengirim ${widget.projectId}.ino ke repo');
      await client.putFile('$path/${widget.projectId}.ino', _code.text, 'Build ${widget.projectId}');
      final started = DateTime.now().toUtc();
      await client.dispatch(path);
      _addLog('INFO', 'Build dimulai di GitHub Actions (esp8266:esp8266:generic)');
      setState(() => _status = 'Compile berjalan');

      final runId = await client.waitForRun(
        after: started,
        onStatus: (s) => setState(() => _status = 'Status: $s'),
      );
      _addLog('OK', 'Build successful (run $runId)');
      setState(() => _status = 'Mengunduh firmware');
      final bin = await client.downloadBin(runId);
      final check = validateEsp8266Bin(bin);
      _addLog(check.valid ? 'OK' : 'ERROR', check.message);
      if (mounted) {
        setState(() {
          _bin = check;
          _status = check.valid ? 'Firmware valid' : 'Firmware ditolak';
        });
      }
    } on GitHubBuildException catch (e) {
      _addLog('ERROR', e.message);
      if (mounted) setState(() => _status = 'Gagal');
    } catch (e) {
      _addLog('ERROR', 'Gagal: $e');
      if (mounted) setState(() => _status = 'Gagal');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valid = _issues.isEmpty;
    final fileName = '${widget.projectId}.ino';

    return Scaffold(
      backgroundColor: StudioColors.bg,
      appBar: AppBar(
        backgroundColor: StudioColors.panel,
        title: Text(widget.projectId, style: const TextStyle(fontSize: 16)),
        actions: [
          IconButton(tooltip: 'Simpan', icon: const Icon(Icons.save_outlined), onPressed: _save),
          IconButton(tooltip: 'Periksa', icon: const Icon(Icons.rule), onPressed: _check),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: StudioColors.panel,
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: StudioColors.cyan, width: 2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.code, size: 16, color: StudioColors.cyan),
                      const SizedBox(width: 6),
                      Text(fileName, style: const TextStyle(color: StudioColors.text)),
                    ],
                  ),
                ),
                const Spacer(),
                StudioChip(
                  label: valid ? 'Valid' : 'Perlu perbaikan',
                  color: valid ? StudioColors.ok : StudioColors.warn,
                  icon: valid ? Icons.check_circle_outline : Icons.warning_amber_outlined,
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: StudioColors.panel,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: StudioColors.border),
              ),
              child: TextField(
                controller: _code,
                expands: true,
                maxLines: null,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 13, height: 1.4),
                decoration: const InputDecoration(border: InputBorder.none),
                keyboardType: TextInputType.multiline,
                onChanged: (_) => _check(),
              ),
            ),
          ),
          SizedBox(
            height: 250,
            child: DefaultTabController(
              length: 3,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: Column(
                  children: [
                    const TabBar(
                      labelColor: StudioColors.cyan,
                      unselectedLabelColor: StudioColors.muted,
                      indicatorColor: StudioColors.cyan,
                      dividerColor: StudioColors.border,
                      tabs: [
                        Tab(text: 'Build Output'),
                        Tab(text: 'Preview'),
                        Tab(text: 'Serial Monitor'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _BuildOutput(lines: _log),
                          _PreviewPanel(
                            projectId: widget.projectId,
                            bin: _bin,
                            sourceIssues: _issues.length,
                          ),
                          const _SerialPanel(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            color: StudioColors.panel,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _busy ? null : _compile,
                    style: FilledButton.styleFrom(
                      backgroundColor: StudioColors.cyan,
                      foregroundColor: StudioColors.bg,
                      disabledBackgroundColor: StudioColors.panelRaised,
                    ),
                    icon: const Icon(Icons.build_outlined),
                    label: Text(_busy ? 'Memproses…' : 'Compile'),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: OutlinedButton.icon(
                    onPressed: null,
                    icon: Icon(Icons.upload_outlined),
                    label: Text('Upload'),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            color: StudioColors.bg,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                Icon(Icons.circle, size: 8, color: _busy ? StudioColors.warn : StudioColors.ok),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _status,
                    style: theme.textTheme.labelSmall?.copyWith(color: StudioColors.muted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  'ESP8266 · belum terhubung',
                  style: theme.textTheme.labelSmall?.copyWith(color: StudioColors.muted),
                ),
                const SizedBox(width: 12),
                Text('115200 bps', style: theme.textTheme.labelSmall?.copyWith(color: StudioColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BuildOutput extends StatelessWidget {
  final List<String> lines;

  const _BuildOutput({required this.lines});

  Color _colorFor(String line) {
    if (line.contains('[OK]')) return StudioColors.ok;
    if (line.contains('[ERROR]')) return StudioColors.error;
    if (line.contains('[WARN]')) return StudioColors.warn;
    return StudioColors.cyan;
  }

  @override
  Widget build(BuildContext context) {
    return StudioPanel(
      child: lines.isEmpty
          ? const Center(
              child: Text('Belum ada proses build.', style: TextStyle(color: StudioColors.muted)),
            )
          : ListView(
              children: [
                for (final l in lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      l,
                      style: TextStyle(color: _colorFor(l), fontFamily: 'monospace', fontSize: 12),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _PreviewPanel extends StatelessWidget {
  final String projectId;
  final BinCheck? bin;
  final int sourceIssues;

  const _PreviewPanel({required this.projectId, required this.bin, required this.sourceIssues});

  Widget _check(String label, bool? ok) {
    final icon = ok == null
        ? Icons.radio_button_unchecked
        : (ok ? Icons.check_circle_outline : Icons.cancel_outlined);
    final color = ok == null ? StudioColors.muted : (ok ? StudioColors.ok : StudioColors.error);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(color: StudioColors.text, fontSize: 13))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final b = bin;
    return StudioPanel(
      child: ListView(
        children: [
          const Text('Informasi firmware', style: TextStyle(color: StudioColors.cyan, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text('Board: ESP8266 ESP-12F (esp8266:esp8266:generic)',
              style: const TextStyle(color: StudioColors.text, fontSize: 13)),
          Text('Proyek: $projectId', style: const TextStyle(color: StudioColors.text, fontSize: 13)),
          Text(
            b == null ? 'File .bin: belum dicompile' : 'File .bin: ${(b.sizeBytes / 1024).toStringAsFixed(1)} KB · ${b.segments} segmen',
            style: const TextStyle(color: StudioColors.text, fontSize: 13),
          ),
          const SizedBox(height: 12),
          const Text('Pemeriksaan', style: TextStyle(color: StudioColors.cyan, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          _check('Sintaks dasar source', sourceIssues == 0),
          _check('Header ESP8266 valid', b == null ? null : b.valid),
          _check('Ukuran dalam batas 1024 KB', b == null ? null : b.sizeBytes <= kEsp8266MaxAppBytes),
          const SizedBox(height: 10),
          const Text(
            'Preview hanya memeriksa format dan ukuran. Firmware belum dijalankan pada hardware apa pun.',
            style: TextStyle(color: StudioColors.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _SerialPanel extends StatelessWidget {
  const _SerialPanel();

  @override
  Widget build(BuildContext context) {
    return const StudioPanel(
      child: Center(
        child: Text(
          'Belum terhubung ke board.\nSerial monitor aktif setelah ESP8266 terhubung lewat USB-serial.',
          textAlign: TextAlign.center,
          style: TextStyle(color: StudioColors.muted),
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
  const _NameDialog();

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
      title: const Text('Proyek baru'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Nama proyek'),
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
