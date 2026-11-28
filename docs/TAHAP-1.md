# Tahap 1: Ringkasan

## Termasuk
- Scaffold Flutter dengan tema graphite dan lime
- Shell navigasi adaptif (NavigationRail di tablet, Drawer di ponsel)
- 13 menu utama dengan tahap fungsionalnya
- Banner DEMO / SIMULATION MODE
- Status bar lima jalur koneksi, semuanya belum diimplementasi
- Skema database PostgreSQL (SQL murni di db/migrations/001_init.sql)
- Backend Express dengan endpoint GET /api/health
- Script migrasi (npm run migrate)

## Keputusan teknis
- ORM Prisma tidak dipakai. Engine Prisma untuk Android tidak tersedia secara resmi, sehingga migrasi dan query memakai driver pg dan SQL langsung.

## Belum termasuk
- Autentikasi dan RBAC (Tahap 2)
- Mode simulasi dan library controller (Tahap 2)
- BLE dan Wi-Fi nyata (Tahap 3)
- NCP (Tahap 4)
- USB, CAN Bus, UART, dan firmware (Tahap 5 dan 6)

## Catatan verifikasi
- Backend: `npm run migrate` dan `GET /api/health` sudah diuji di Termux.
- Aplikasi Flutter belum dikompilasi. Jalankan `flutter analyze` di PC sebelum melanjutkan.
