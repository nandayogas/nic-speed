import 'package:flutter/material.dart';
import '../../core/ncp/ncp_protocol.dart';

/// Menampilkan identitas dari controller. Hanya field yang dilaporkan controller yang ditampilkan.
class NcpIdentityCard extends StatelessWidget {
  final NcpIdentity identity;

  const NcpIdentityCard({super.key, required this.identity});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = <(String, String)>[
      if (identity.manufacturer != null) ('Produsen', identity.manufacturer!),
      if (identity.model != null) ('Model', identity.model!),
      if (identity.hardwareRevision != null) ('Revisi hardware', identity.hardwareRevision!),
      if (identity.chipFamily != null) ('Keluarga chip', identity.chipFamily!),
      if (identity.firmwareVersion != null) ('Versi firmware', identity.firmwareVersion!),
      if (identity.protocolVersion != null) ('Versi NCP', '${identity.protocolVersion}'),
      if (identity.deviceId != null) ('ID perangkat', identity.deviceId!),
      if (identity.capabilities.isNotEmpty) ('Kemampuan', identity.capabilities.join(', ')),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Identitas dari controller (NCP v1)', style: theme.textTheme.labelSmall),
            const SizedBox(height: 10),
            if (rows.isEmpty)
              Text('Controller tidak melaporkan identitas.', style: theme.textTheme.bodySmall)
            else
              ...rows.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 130, child: Text(r.$1, style: theme.textTheme.bodySmall)),
                      Expanded(child: Text(r.$2, style: theme.textTheme.bodyMedium)),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 4),
            Text(
              'Hanya field yang dilaporkan controller yang ditampilkan.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
