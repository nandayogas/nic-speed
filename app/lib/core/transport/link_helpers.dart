import '../ncp/ncp_protocol.dart';
import 'connection_hub.dart';

/// Benar jika ada satu jalur yang benar-benar terhubung atau terjangkau.
/// Terjangkau belum berarti controller NCP, itu harus dibuktikan dengan identifikasi.
bool anyLinkConnected(ConnectionHub hub) =>
    hub.ble.isConnected || hub.usb.isConnected || hub.wifi.reachable == true;

/// Identitas dari jalur mana pun yang sudah berhasil diidentifikasi.
NcpIdentity? activeIdentity(ConnectionHub hub) =>
    hub.ble.identity ?? hub.usb.identity ?? hub.wifi.identity;
