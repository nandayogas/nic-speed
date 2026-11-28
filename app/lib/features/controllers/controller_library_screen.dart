import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/widgets/nic_widgets.dart';

(String, Color) _compat(String code) => switch (code) {
      'VERIFIED' => ('Terverifikasi', NicColors.racingLime),
      'PARTIAL' => ('Sebagian', NicColors.warning),
      'UNSUPPORTED' => ('Tidak didukung', NicColors.danger),
      _ => ('Belum diuji', NicColors.mutedGrey),
    };

class ControllerLibraryScreen extends StatefulWidget {
  final ApiClient api;

  const ControllerLibraryScreen({super.key, required this.api});

  @override
  State<ControllerLibraryScreen> createState() => _ControllerLibraryScreenState();
}

class _ControllerLibraryScreenState extends State<ControllerLibraryScreen> {
  List<Map<String, dynamic>>? _items;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await widget.api.controllers();
      if (mounted) setState(() => _items = items);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Gagal memuat library controller. Tarik ke bawah untuk mencoba lagi.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _centered(BuildContext context, Widget child) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.6,
          child: Center(child: child),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = _items;

    Widget body;
    if (items == null && _error == null) {
      body = _centered(context, const CircularProgressIndicator());
    } else if (items == null) {
      body = _centered(
        context,
        Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error!, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
        ),
      );
    } else if (items.isEmpty) {
      body = _centered(context, Text('Belum ada entri controller.', style: theme.textTheme.bodySmall));
    } else {
      body = ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: items.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Hanya controller yang sudah diuji yang bisa ditandai Terverifikasi. '
                'Entri lain tetap Belum diuji.',
                style: theme.textTheme.bodySmall,
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ControllerCard(c: items[index - 1]),
          );
        },
      );
    }

    return RefreshIndicator(
      color: NicColors.racingLime,
      onRefresh: _load,
      child: body,
    );
  }
}

class _ControllerCard extends StatelessWidget {
  final Map<String, dynamic> c;

  const _ControllerCard({required this.c});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, color) = _compat(c['compatibility'] as String? ?? 'NOT_TESTED');
    final subtitle = [c['manufacturer'], c['processorFamily']].whereType<String>().join(' · ');
    final protocol = c['protocolVersion'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c['name'] as String? ?? '-', style: theme.textTheme.titleMedium),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(subtitle, style: theme.textTheme.bodySmall),
                  ],
                  if (protocol is String) ...[
                    const SizedBox(height: 4),
                    Text('Protokol $protocol', style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            StatusBadge(label: label, color: color),
          ],
        ),
      ),
    );
  }
}
