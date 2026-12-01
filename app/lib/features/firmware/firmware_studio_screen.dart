import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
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
      builder: (_) => const _TextInputDialog(title: 'Proyek baru', label: 'Nama proyek', action: 'Buat'),
    );
    if (name == null || name.isEmpty) return;
    final id = await _store.create(name);
    await _load();
    if (mounted) await _open(id);
  }

  void _about() {
    showAboutDialog(
      context: context,
      applicationName: 'NIC Firmware Studio',
      applicationVersion: '0.1.0',
      children: const [
        Text('Board: ESP8266 ESP-12F (esp8266:esp8266:generic).'),
        SizedBox(height: 8),
        Text('Firmware yang dihasilkan belum diuji di hardware. Upload belum tersedia.'),
      ],
    );
  }

  void _snackList(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onAction(String action, String id) async {
    switch (action) {
      case 'rename':
        await _rename(id);
      case 'export':
        await _exportProject(id);
      case 'delete':
        await _delete(id);
    }
  }

  Future<void> _rename(String id) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _TextInputDialog(title: 'Ganti nama', label: 'Nama baru', action: 'Simpan'),
    );
    if (name == null || name.isEmpty) return;
    try {
      await _store.rename(id, name);
      await _load();
    } on ArgumentError catch (e) {
      _snackList(e.message.toString());
    }
  }

  Future<void> _exportProject(String id) async {
    final path = await _store.exportZip(id);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(path)], text: 'Sumber firmware $id'),
    );
  }

  Future<void> _delete(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Hapus proyek $id?'),
        content: const Text('Semua file dan backup proyek ini akan dihapus permanen dari HP.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: StudioColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _store.delete(id);
    await _load();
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
        actions: [
          IconButton(tooltip: 'Tentang', icon: const Icon(Icons.info_outline), onPressed: _about),
        ],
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
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert, color: StudioColors.muted),
                              color: StudioColors.panelRaised,
                              onSelected: (action) => _onAction(action, id),
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'rename', child: Text('Ganti nama')),
                                PopupMenuItem(value: 'export', child: Text('Ekspor sumber (.zip)')),
                                PopupMenuItem(value: 'delete', child: Text('Hapus proyek')),
                              ],
                            ),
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

/// Editor: tab file di atas, kode di tengah, panel Build Output / Preview / Serial di bawah, dan status bar.
class _ProjectEditor extends StatefulWidget {
  final String projectId;
  final ProjectStore store;

  const _ProjectEditor({required this.projectId, required this.store});

  @override
  State<_ProjectEditor> createState() => _ProjectEditorState();
}

class _ProjectEditorState extends State<_ProjectEditor> {
  final _code = CodeController();
  List<String> _files = [];
  late String _current;
  List<SourceIssue> _issues = [];
  BinCheck? _bin;
  final List<String> _log = [];
  String _status = 'Siap';
  bool _busy = false;
  String? _binPath;

  String get _mainFile => '${widget.projectId}.ino';

  @override
  void initState() {
    super.initState();
    _current = _mainFile;
    _loadFiles();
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

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _loadFiles() async {
    _files = await widget.store.files(widget.projectId);
    _binPath ??= await widget.store.latestBin(widget.projectId);
    _code.text = await widget.store.read(widget.projectId, _current);
    if (mounted) {
      setState(() => _issues = checkSource(_code.text, isMainSketch: _current == _mainFile));
    }
  }

  Future<void> _saveCurrent() => widget.store.write(widget.projectId, _current, _code.text);

  Future<void> _save() async {
    await _saveCurrent();
    _addLog('INFO', '$_current tersimpan');
    if (mounted) setState(() => _status = 'Tersimpan');
  }

  Future<void> _selectFile(String name) async {
    if (name == _current) return;
    await _saveCurrent();
    final text = await widget.store.read(widget.projectId, name);
    _code.text = text;
    if (mounted) {
      setState(() {
        _current = name;
        _issues = checkSource(text, isMainSketch: name == _mainFile);
      });
    }
  }

  void _check() {
    final issues = checkSource(_code.text, isMainSketch: _current == _mainFile);
    setState(() {
      _issues = issues;
      _status = issues.isEmpty ? 'Tidak ada masalah sintaks dasar' : 'Ada ${issues.length} masalah';
    });
    for (final i in issues.take(5)) {
      _addLog('WARN', '$_current baris ${i.line}: ${i.message}');
    }
    if (issues.isEmpty) _addLog('OK', 'Pemeriksaan $_current lolos');
  }

  Future<void> _addFile() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _TextInputDialog(
        title: 'File baru',
        label: 'Nama file (config.h atau driver.cpp)',
        action: 'Tambah',
      ),
    );
    if (name == null || name.isEmpty) return;
    try {
      await widget.store.addFile(widget.projectId, name);
      _addLog('INFO', 'File $name ditambahkan');
      await _loadFiles();
      await _selectFile(name);
    } on ArgumentError catch (e) {
      _snack(e.message.toString());
    }
  }

  Future<void> _backup() async {
    await _saveCurrent();
    final path = await widget.store.backupSources(widget.projectId);
    _addLog('OK', 'Backup sumber disimpan di ${path.split('/').last}');
    _snack('Backup tersimpan');
  }

  Future<void> _openHistory() async {
    await _saveCurrent();
    if (!mounted) return;
    final restored = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => _VersionsPage(projectId: widget.projectId, store: widget.store)),
    );
    if (restored == true) {
      await _loadFiles();
      _addLog('OK', 'Versi dipulihkan. Kondisi sebelumnya sudah dibackup.');
      if (mounted) setState(() => _status = 'Versi dipulihkan');
    }
  }

  Future<void> _exportBin() async {
    final path = _binPath;
    if (path == null) {
      _snack('Belum ada firmware .bin untuk diekspor');
      return;
    }
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path)],
        text: 'Firmware ${widget.projectId}.bin (belum diuji di hardware)',
      ),
    );
    if (result.status == ShareResultStatus.success) {
      _addLog('OK', 'Firmware diekspor');
    }
  }

  Future<String?> _askToken() => showDialog<String>(
        context: context,
        builder: (_) => const _TokenDialog(),
      );

  Future<void> _compile() async {
    await _saveCurrent();
    final names = await widget.store.files(widget.projectId);

    final texts = <String, String>{};
    final issues = <String>[];
    for (final n in names) {
      final t = await widget.store.read(widget.projectId, n);
      texts[n] = t;
      for (final i in checkSource(t, isMainSketch: n == _mainFile)) {
        issues.add('$n baris ${i.line}: ${i.message}');
      }
    }
    if (issues.isNotEmpty) {
      for (final i in issues.take(5)) {
        _addLog('ERROR', i);
      }
      _addLog('ERROR', 'Compile dibatalkan: perbaiki masalah sumber dulu');
      return;
    }

    final token = GitHubSession.token ?? await _askToken();
    if (token == null || token.isEmpty) return;
    GitHubSession.token = token;

    setState(() {
      _busy = true;
      _bin = null;
      _status = 'Backup sumber';
    });
    try {
      await widget.store.backupSources(widget.projectId);
      _addLog('INFO', 'Backup sumber dibuat sebelum compile');

      final client = GitHubBuildClient(token);
      final path = 'projects/${widget.projectId}';
      for (final n in texts.keys) {
        _addLog('INFO', 'Mengirim $n ke repo');
        await client.putFile('$path/$n', texts[n]!, 'Build ${widget.projectId}');
      }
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
      if (check.valid) {
        final saved = await widget.store.saveBin(widget.projectId, bin);
        _addLog('OK', 'Firmware disimpan sebagai ${saved.split('/').last}');
        _binPath = saved;
      }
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

    return Scaffold(
      backgroundColor: StudioColors.bg,
      appBar: AppBar(
        backgroundColor: StudioColors.panel,
        title: Text(widget.projectId, style: const TextStyle(fontSize: 16)),
        actions: [
          IconButton(tooltip: 'Simpan', icon: const Icon(Icons.save_outlined), onPressed: _save),
          IconButton(tooltip: 'Periksa', icon: const Icon(Icons.rule), onPressed: _check),
          IconButton(tooltip: 'Backup sumber', icon: const Icon(Icons.archive_outlined), onPressed: _backup),
          IconButton(tooltip: 'Riwayat versi', icon: const Icon(Icons.history), onPressed: _openHistory),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: StudioColors.panel,
            padding: const EdgeInsets.fromLTRB(4, 0, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final f in _files)
                          _FileTab(
                            name: f,
                            active: f == _current,
                            onTap: () => _selectFile(f),
                          ),
                        IconButton(
                          tooltip: 'File baru',
                          icon: const Icon(Icons.add, color: StudioColors.cyan),
                          onPressed: _addFile,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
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
                            onExport: _binPath == null ? null : _exportBin,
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
                Expanded(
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

class _FileTab extends StatelessWidget {
  final String name;
  final bool active;
  final VoidCallback onTap;

  const _FileTab({required this.name, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: active ? StudioColors.cyan : Colors.transparent, width: 2),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.code, size: 15, color: active ? StudioColors.cyan : StudioColors.muted),
            const SizedBox(width: 6),
            Text(
              name,
              style: TextStyle(color: active ? StudioColors.text : StudioColors.muted, fontSize: 13),
            ),
          ],
        ),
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
  final VoidCallback? onExport;

  const _PreviewPanel({
    required this.projectId,
    required this.bin,
    required this.sourceIssues,
    this.onExport,
  });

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
          const Text('Board: ESP8266 ESP-12F (esp8266:esp8266:generic)',
              style: TextStyle(color: StudioColors.text, fontSize: 13)),
          Text('Proyek: $projectId', style: const TextStyle(color: StudioColors.text, fontSize: 13)),
          Text(
            b == null
                ? 'File .bin: belum dicompile'
                : 'File .bin: ${(b.sizeBytes / 1024).toStringAsFixed(1)} KB · ${b.segments} segmen',
            style: const TextStyle(color: StudioColors.text, fontSize: 13),
          ),
          const SizedBox(height: 12),
          const Text('Pemeriksaan', style: TextStyle(color: StudioColors.cyan, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          _check('Sintaks dasar semua file', sourceIssues == 0),
          _check('Header ESP8266 valid', b == null ? null : b.valid),
          _check('Ukuran dalam batas 1024 KB', b == null ? null : b.sizeBytes <= kEsp8266MaxAppBytes),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onExport,
            icon: const Icon(Icons.ios_share, color: StudioColors.cyan),
            label: const Text('Ekspor .bin', style: TextStyle(color: StudioColors.cyan)),
          ),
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

class _TextInputDialog extends StatefulWidget {
  final String title;
  final String label;
  final String action;

  const _TextInputDialog({required this.title, required this.label, required this.action});

  @override
  State<_TextInputDialog> createState() => _TextInputDialogState();
}

class _TextInputDialogState extends State<_TextInputDialog> {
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
        decoration: InputDecoration(labelText: widget.label),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(widget.action),
        ),
      ],
    );
  }
}

/// Daftar backup proyek. Pemulihan selalu meminta konfirmasi.
class _VersionsPage extends StatefulWidget {
  final String projectId;
  final ProjectStore store;

  const _VersionsPage({required this.projectId, required this.store});

  @override
  State<_VersionsPage> createState() => _VersionsPageState();
}

class _VersionsPageState extends State<_VersionsPage> {
  List<String> _versions = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final v = await widget.store.versions(widget.projectId);
    if (mounted) setState(() => _versions = v);
  }

  /// Mengubah nama folder 2026-12-01T10-30-00 menjadi 2026-12-01 10:30:00.
  static String _pretty(String v) {
    final parts = v.split('T');
    if (parts.length != 2) return v;
    return '${parts[0]} ${parts[1].replaceAll('-', ':')} UTC';
  }

  Future<void> _restore(String version) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Pulihkan versi ini?'),
        content: Text(
          'File proyek saat ini akan diganti dengan versi ${_pretty(version)}. '
          'Kondisi sekarang akan dibackup dulu.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Pulihkan')),
        ],
      ),
    );
    if (ok != true) return;
    await widget.store.restoreVersion(widget.projectId, version);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: StudioColors.bg,
      appBar: AppBar(
        backgroundColor: StudioColors.panel,
        title: Text('Riwayat · ${widget.projectId}', style: const TextStyle(fontSize: 16)),
      ),
      body: _versions.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Belum ada backup. Backup dibuat otomatis setiap compile, atau lewat tombol arsip.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: StudioColors.muted),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final v in _versions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: StudioPanel(
                      child: Row(
                        children: [
                          const Icon(Icons.history, color: StudioColors.cyan),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _pretty(v),
                              style: const TextStyle(color: StudioColors.text, fontSize: 13),
                            ),
                          ),
                          TextButton(
                            onPressed: () => _restore(v),
                            child: const Text('Pulihkan', style: TextStyle(color: StudioColors.cyan)),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
