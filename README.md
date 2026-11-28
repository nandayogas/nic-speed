# NIC SPEED

PRECISION. PERFORMANCE. CONTROL.

Platform keterhubungan, pemantauan, dan konfigurasi controller CDI yang dapat diprogram.

## Status Tahap

| Tahap | Isi | Status |
|---|---|---|
| 1 | Scaffold proyek, sistem desain, shell navigasi 13 menu, status koneksi lima jalur, skema database, endpoint health | Selesai (belum dikompilasi di lingkungan ini) |
| 2 | Mode simulasi dan library controller | Belum |
| 3 | Connection manager BLE dan Wi-Fi | Belum |
| 4 | Implementasi NCP (NIC Communication Protocol) | Belum |
| 5 | USB, CAN Bus, UART | Belum |
| 6 | Integrasi controller NIC nyata setelah validasi hardware | Belum |

Autentikasi, RBAC, dan endpoint CRUD belum ada di Tahap 1. Itu masuk Tahap 2 bersama simulasi.

## Struktur

- `app/` Aplikasi Android (Flutter/Dart)
- `backend/` REST API (Node.js, Express, Prisma, PostgreSQL)
- `docs/` Dokumentasi

## Menjalankan

Aplikasi:
```
cd app
flutter pub get
flutter run
```

Backend:
```
cd backend
cp .env.example .env   # isi DATABASE_URL
npm install
npx prisma migrate dev --name init
npm run dev
```

Cek kesehatan: `GET http://localhost:4000/api/health`

## Prinsip

- Tidak ada koneksi fisik yang dipalsukan. Tanpa perangkat, aplikasi menampilkan DEMO / SIMULATION MODE.
- Parameter ignition terkunci sampai controller, firmware, kompatibilitas mesin, dan validasi keselamatan terverifikasi.
- Tidak ada nilai timing, batas RPM, atau pinout yang dibuat tanpa sumber terverifikasi.
