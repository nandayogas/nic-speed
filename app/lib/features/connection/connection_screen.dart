import 'package:flutter/material.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/transport/connection_hub.dart';
import '../../core/transport/link_helpers.dart';
import '../../core/widgets/nic_ui.dart';
import '../devices/bluetooth_screen.dart';
import '../devices/usb_screen.dart';
import '../devices/wifi_screen.dart';

class ConnectionScreen extends StatefulWidget {
  final ConnectionHub hub;

  const ConnectionScreen({super.key, required this.hub});

  @override
  State<ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends State<ConnectionScreen> {
  int _segment = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hub = widget.hub;
    return ListenableBuilder(
      listenable: hub,
      builder: (context, _) {
        final connected = anyLinkConnected(hub);
        final identity = activeIdentity(hub);
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: NicSegment(
                labels: const ['WiFi', 'Bluetooth', 'USB'],
                selected: _segment,
                onChanged: (i) => setState(() => _segment = i),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: connected ? NicColors.racingLime : NicColors.border,
                        width: 3,
                      ),
                      color: NicColors.charcoal,
                    ),
                    child: Icon(
                      _segment == 0 ? Icons.wifi : (_segment == 1 ? Icons.bluetooth : Icons.usb),
                      size: 48,
                      color: connected ? NicColors.racingLime : NicColors.mutedGrey,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    connected ? 'Terhubung' : 'Belum terhubung',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    identity == null
                        ? 'Belum diidentifikasi'
                        : '${identity.model ?? identity.chipFamily ?? 'Controller'} · NCP v${identity.protocolVersion ?? '-'}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (identity != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: NicColors.charcoal,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: NicColors.border),
                  ),
                  child: Column(
                    children: [
                      _DetailRow(label: 'ID perangkat', value: identity.deviceId ?? 'Tidak dilaporkan'),
                      _DetailRow(label: 'Firmware', value: identity.firmwareVersion ?? 'Tidak dilaporkan'),
                      _DetailRow(label: 'Keluarga chip', value: identity.chipFamily ?? 'Tidak dilaporkan'),
                    ],
                  ),
                ),
              ),
            const Divider(height: 24),
            Expanded(
              child: switch (_segment) {
                0 => WifiScreen(wifi: hub.wifi),
                1 => BluetoothScreen(ble: hub.ble),
                _ => UsbScreen(usb: hub.usb),
              },
            ),
          ],
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          const Spacer(),
          Flexible(child: Text(value, style: theme.textTheme.bodyMedium, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}
