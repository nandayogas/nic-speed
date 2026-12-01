# NIC SPEED

**PRECISION. PERFORMANCE. CONTROL.**

Aplikasi Android untuk mengenali, memantau, dan mengonfigurasi controller CDI yang dapat diprogram, lengkap dengan studio firmware untuk ESP8266 dan ESP32.

> Status: pengembangan. Belum ada controller NIC sungguhan yang sudah diuji. Jangan dipakai untuk mengubah parameter mesin.

## Mulai cepat

Aplikasi langsung terbuka di **Dashboard** dalam **Demo Mode**. Tidak perlu controller, tidak perlu login, dan tidak perlu server. Data yang tampil adalah data contoh dan diberi label DEMO.

Login ke server hanya diperlukan untuk library controller dan profil tersimpan. Login bisa dilakukan lewat Pengaturan, dan itu opsional.

## Fitur yang tersedia

| Menu | Isi | Perlu hardware? |
|---|---|---|
| Dashboard | Gauge RPM, tegangan, profil aktif, status koneksi | Tidak (Demo Mode) |
| Tuning | Ignition Map, Timing, Rumble Idle, Rumble Pattern, Multiple Profiles, Firmware Studio | Tidak. Modul pengapian terkunci |
| Live Data | Gauge RPM, riwayat RPM, suhu | Tidak (Demo Mode) |
| Koneksi | WiFi, Bluetooth, USB untuk identifikasi NCP | Opsional |
| Pengaturan | Mode, identitas controller, akun server | Tidak |

### Modul yang terkunci

Ignition Map, Timing Control, Rumble Idle, dan Rumble Pattern bisa dibuka dan dilihat, tapi tidak bisa mengubah nilai. Kurva yang tampil hanya contoh bentuk dan diberi label "bukan data motor". Syarat untuk membuka kunci:

1. Controller sudah terverifikasi di pustaka controller.
2. Firmware melaporkan kemampuan modul itu lewat NCP.
3. Kompatibilitas mesin sudah dikonfirmasi dari sumber resmi, misalnya buku servis.
4. Uji keselamatan di bangku sudah dilakukan sebelum dipasang di motor.

## Firmware Studio

Firmware Studio ada di **Tuning → Firmware Studio**.

- **Editor**: beberapa file per proyek (`.ino`, `.h`, `.cpp`), tab file, dan pemeriksaan sintaks dasar.
- **Compile**: kode dikirim ke repo ini dan dibuild di GitHub Actions (`esp8266:esp8266:generic`, core 3.1.2). Hasilnya diunduh sebagai `.bin`. Perlu token GitHub.
- **Validasi**: file `.bin` diperiksa magic byte ESP8266, jumlah segmen, dan batas ukuran 1024 KB.
- **Backup**: semua file disalin ke `versions/` sebelum setiap compile. `.bin` yang valid juga disimpan di sana.
- **Riwayat versi**: daftar backup dan pemulihan dengan konfirmasi. Kondisi sekarang dibackup dulu sebelum pemulihan.
- **Upload**: nonaktif. Upload hanya akan aktif setelah ESP8266 diuji dan pengguna mengonfirmasi.

Token GitHub yang dibutuhkan:
- Fine-grained token dengan akses hanya ke repo ini.
- Izin **Contents** dan **Actions** dengan akses baca dan tulis.
- Token hanya disimpan di memori selama aplikasi terbuka.

## Menjalankan backend

Backend berjalan di Vercel dan terhubung ke PostgreSQL di Neon.

Variabel lingkungan yang dibutuhkan:
- `DATABASE_URL`: connection string Neon, dengan `?sslmode=require`
- `JWT_SECRET`: string acak panjang

Untuk menjalankan lokal (misalnya di Termux):

```
cd backend
cp .env.example .env     # isi DATABASE_URL dan JWT_SECRET
npm install
npm run migrate          # membuat tabel dan mengisi library controller
npm start                # http://127.0.0.1:4000/api/health
```

Endpoint utama ada di `docs/NCP-v1.md` dan bagian API di kode `backend/src/routes/`.

Akun pertama yang didaftarkan otomatis menjadi ADMIN. Akun berikutnya menjadi VIEWER.

## Membangun aplikasi Android

Aplikasi dibangun otomatis di GitHub Actions (`.github/workflows/android.yml`) setiap push ke `main`:
1. `flutter create` untuk membuat folder `android/`, karena folder itu tidak disimpan di repo.
2. Skrip `add_android_permissions.py` menambahkan izin Bluetooth, lokasi, dan internet ke manifest.
3. `flutter analyze`, lalu `flutter test`.
4. `flutter build apk --debug`. APK diunggah sebagai artifact `nic-speed-debug-apk`.

Dependensi yang dikunci versinya:
- `flutter_blue_plus` 1.36.8
- `permission_handler` 11.3.1
- `usb_serial` dari repositori AppsDevTeam v0.8.0 (versi pub 0.5.2 tidak bisa dibuild dengan Gradle modern)
- `archive` 3.6.1, `path_provider` 2.1.4

## Firmware ESP32

Firmware ada di `firmware/nic_ncp/`. Dikompilasi di GitHub Actions (`.github/workflows/firmware.yml`) dengan arduino-cli, core `esp32:esp32@2.0.17`, dan ArduinoJson 6.21.5. Partisi `huge_app` dipakai karena ukuran sketch.

Firmware menyediakan tiga jalur NCP:
- **Wi-Fi**: controller membuat jaringan `NIC-xxxx`. Alamatnya `192.168.4.1`, port `80`, endpoint `/ncp/v1/message`.
- **BLE**: layanan `4e490001-...`, karakteristik RX dan TX. Detailnya ada di `docs/NCP-v1.md`.
- **USB serial**: satu amplop JSON per baris, 115200 baud.

Identitas yang dilaporkan diatur di `config.h`. Field yang kosong tidak dikirim ke aplikasi, dan chip dibaca langsung dari perangkat.

**Sebelum dipakai di luar lab**, isi `NCP_AP_PASSWORD` di `config.h` (minimal 8 karakter). Saat ini AP-nya terbuka.

## Keamanan

- Akun uji `admin@nicspeed.local` memakai password yang tercatat di chat pengembangan. Ganti sebelum dipakai orang lain, dan jangan commit password ke repo.
- `JWT_SECRET` dan `DATABASE_URL` hanya disimpan di Vercel dan di `backend/.env` lokal. File `.env` tidak masuk git.
- NCP v1 belum punya enkripsi dan otorisasi. Perangkat tidak boleh dipakai untuk mengubah parameter mesin sampai NCP v2 selesai.
- ESP8266 hanya menerima logika 3,3 V. Jangan hubungkan GPIO langsung ke tegangan 5 V atau ke rangkaian pengapian.

## Status

| Tahap | Isi | Status |
|---|---|---|
| 1 | Shell Android, navigasi, status lima jalur | Selesai |
| 2 | Backend, login, library, simulasi, perangkat, konfigurasi, diagnostik, dan layarnya | Selesai |
| 3 | Bluetooth BLE dan Wi-Fi (pindai, hubungkan, cek jangkauan) | Selesai di sisi aplikasi |
| 4 | Protokol NCP v1, identifikasi lewat BLE, Wi-Fi, USB, firmware referensi ESP32 | Selesai di sisi software |
| 5 | USB serial (CAN dilewati) | Selesai di sisi software |
| 6 | Integrasi controller NIC sungguhan | Belum dimulai, menunggu hardware |
| FS | Firmware Studio: editor, compile, validasi, riwayat | Selesai di sisi software |

Yang belum ada: upload firmware, serial monitor dengan data board, layout tablet dan desktop, dan tes fisik dengan controller sungguhan.

Panduan tes di HP ada di `docs/TEST-CHECKLIST.md`.

## Lisensi dan pihak ketiga

- Dependensi pihak ketiga punya lisensinya sendiri. Periksa halaman **License** masing-masing di pub.dev atau di repositorinya sebelum rilis publik.
- Jangan memakai nama, logo, atau merek pihak ketiga tanpa izin di materi pemasaran.
