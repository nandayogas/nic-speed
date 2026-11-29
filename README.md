# NIC SPEED

**PRECISION. PERFORMANCE. CONTROL.**

Platform Android untuk mengenali, memantau, dan mengonfigurasi controller CDI yang dapat diprogram.

> Status: pengembangan awal. Belum ada perangkat NIC sungguhan yang sudah diuji. Jangan dipakai untuk mengubah parameter mesin.

## Struktur

```
app/           Aplikasi Flutter (Android)
backend/       REST API (Node.js, Express, PostgreSQL)
firmware/      Firmware referensi ESP32 (Arduino)
docs/          Spesifikasi, termasuk NCP-v1.md
.github/       Workflow CI dan skrip pendukung
```

## Status tahap

| Tahap | Isi | Status |
|---|---|---|
| 1 | Shell Android, navigasi 13 menu, status lima jalur | Selesai |
| 2 | Backend (login JWT, RBAC, library controller, simulasi, perangkat, konfigurasi, diagnostik) dan layarnya | Selesai |
| 3 | Bluetooth BLE (pindai, hubungkan, baca layanan) dan Wi-Fi (cek jangkauan) | Selesai di sisi aplikasi |
| 4 | Protokol NCP v1, identifikasi lewat BLE, Wi-Fi, dan USB, firmware referensi ESP32 | Selesai di sisi software |
| 5 | USB serial dan UART (CAN dilewati) | Selesai di sisi software |
| 6 | Integrasi controller NIC sungguhan | Belum dimulai, menunggu hardware |

Yang belum ada: tes fisik dengan ESP32, CAN Bus, OTA firmware, enkripsi dan otorisasi NCP (direncanakan di NCP v2), serta pengeditan peta pengapian (sengaja dikunci).

## Menjalankan backend

Backend berjalan di Vercel dan terhubung ke PostgreSQL di Neon.

Variabel lingkungan yang dibutuhkan:
- `DATABASE_URL`: connection string Neon, dengan `?sslmode=require`
- `JWT_SECRET`: string acak panjang, misalnya dari `node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"`

Untuk menjalankan lokal (misalnya di Termux):

```
cd backend
cp .env.example .env     # isi DATABASE_URL dan JWT_SECRET
npm install
npm run migrate          # membuat tabel dan mengisi library controller
npm start                # http://127.0.0.1:4000/api/health
```

Migrasi ada di `backend/db/migrations/` dan dijalankan berurutan. Migrasi bisa dijalankan ulang dengan aman.

Endpoint utama:
- `GET /api/health`
- `POST /api/auth/register`, `POST /api/auth/login`, `GET /api/auth/me`
- `GET /api/controllers`, `POST /api/controllers` (ADMIN, ENGINEER)
- `GET /api/devices`, `POST /api/devices` (ADMIN, ENGINEER)
- `GET /api/configs`, `POST /api/configs` (ADMIN, ENGINEER). Payload yang memuat parameter ignition ditolak.
- `GET /api/diagnostics`, `POST /api/diagnostics` (ADMIN, ENGINEER)
- `GET /api/simulation/telemetry` (selalu berlabel SIMULATION)

Akun pertama yang didaftarkan otomatis menjadi ADMIN. Akun berikutnya menjadi VIEWER.

## Membangun aplikasi Android

Aplikasi dibangun otomatis di GitHub Actions (`.github/workflows/android.yml`) setiap push ke `main`. Langkahnya:
1. `flutter create` untuk membuat folder `android/`, karena folder itu tidak disimpan di repo.
2. Skrip `add_android_permissions.py` menambahkan izin Bluetooth, lokasi, dan internet ke manifest.
3. `flutter analyze`, lalu `flutter test`.
4. `flutter build apk --debug`. APK diunggah sebagai artifact `nic-speed-debug-apk`.

Unduh APK dari tab **Actions**, lalu pasang di Android. Izinkan instalasi dari sumber tidak dikenal jika diminta.

Dependensi yang dikunci versinya:
- `flutter_blue_plus` 1.36.8
- `permission_handler` 11.3.1
- `usb_serial` dari repositori AppsDevTeam v0.8.0 (versi pub 0.5.2 tidak bisa dibuild dengan Gradle modern)

## Firmware ESP32

Firmware ada di `firmware/nic_ncp/`. Dikompilasi di GitHub Actions (`.github/workflows/firmware.yml`) dengan arduino-cli, core `esp32:esp32@2.0.17`, dan ArduinoJson 6.21.5. Partisi `huge_app` dipakai karena ukuran sketch.

Firmware menyediakan tiga jalur NCP:
- **Wi-Fi**: controller membuat jaringan `NIC-xxxx`. Alamatnya `192.168.4.1`, port `80`, endpoint `/ncp/v1/message`.
- **BLE**: layanan `4e490001-...`, karakteristik RX dan TX. Detailnya ada di `docs/NCP-v1.md`.
- **USB serial**: satu amplop JSON per baris, 115200 baud.

Identitas yang dilaporkan diatur di `config.h`. Field yang kosong tidak dikirim ke aplikasi, dan chip dibaca langsung dari perangkat. Tidak ada nilai yang dikarang.

**Sebelum dipakai di luar lab**, isi `NCP_AP_PASSWORD` di `config.h` (minimal 8 karakter). Saat ini AP-nya terbuka.

## Keamanan

- Akun uji `admin@nicspeed.local` memakai password yang tercatat di chat pengembangan. Ganti sebelum dipakai orang lain, dan jangan commit password ke repo.
- `JWT_SECRET` dan `DATABASE_URL` hanya disimpan di Vercel dan di `backend/.env` lokal. File `.env` tidak masuk git.
- NCP v1 belum punya enkripsi dan otorisasi. Perangkat tidak boleh dipakai untuk mengubah parameter mesin sampai NCP v2 selesai.

## Spesifikasi

Lihat `docs/NCP-v1.md` untuk format pesan, kode error, transport, dan alur handshake.

## Lisensi dan pihak ketiga

- Dependensi pihak ketiga (`flutter_blue_plus`, `permission_handler`, `usb_serial`, dan lainnya) punya lisensinya sendiri. Periksa halaman **License** masing-masing di pub.dev atau di repositorinya sebelum rilis publik.
- Jangan memakai nama, logo, atau merek pihak ketiga tanpa izin di materi pemasaran.
