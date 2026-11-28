# Tahap 1: Ringkasan

## Termasuk
- Scaffold Flutter dengan tema graphite dan lime sesuai palet resmi
- Shell navigasi adaptif: NavigationRail di tablet, Drawer di ponsel
- 13 menu utama dengan tahap fungsionalnya masing-masing
- Banner DEMO / SIMULATION MODE yang selalu tampil
- Status bar lima jalur koneksi (BLE, Wi-Fi, USB, CAN Bus, UART), semuanya belum diimplementasi
- Skema Prisma: User, Controller, Device, FirmwareRecord, ConfigProfile, DiagnosticEvent, AuditLog
- Endpoint GET /api/health

## Belum termasuk
- Autentikasi dan RBAC (Tahap 2)
- Mode simulasi dan library controller (Tahap 2)
- Koneksi BLE dan Wi-Fi nyata (Tahap 3)
- NCP (Tahap 4)
- USB, CAN Bus, UART, dan firmware (Tahap 5 dan 6)

## Catatan verifikasi
Kode Tahap 1 ditulis tanpa dijalankan. Flutter SDK dan akses jaringan tidak tersedia di lingkungan pembuatan, jadi jalankan `flutter analyze` dan `npx prisma validate` sebelum melanjutkan.
