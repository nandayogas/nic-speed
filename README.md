# NIC SPEED - Firmware Development Studio

**PRECISION. PERFORMANCE. CONTROL.**

Aplikasi Android untuk menulis, memeriksa, mengompilasi, dan memvalidasi firmware ESP8266 (ESP-12F).

> Status: pengembangan. Belum ada upload ke hardware. Tombol Upload dinonaktifkan sampai board diuji.

## Fitur

- **Proyek**: buat, buka, dan simpan proyek. Setiap proyek bisa berisi beberapa file (`.ino`, `.h`, `.cpp`).
- **Editor**: syntax highlighting C/C++ Arduino, tab file, dan pemeriksaan sintaks dasar (kurung, tanda kutip, komentar, `setup()`, `loop()`).
- **Compile**: source dikirim ke repo ini dan dibuild di GitHub Actions dengan `esp8266:esp8266:generic` core 3.1.2. File `.bin` diunduh ke aplikasi.
- **Validasi `.bin`**: magic byte ESP8266 (0xE9), jumlah segmen, dan batas 1024 KB. File yang tidak valid ditolak.
- **Build Output**: log proses build dengan level INFO, OK, WARN, dan ERROR.
- **Preview**: informasi firmware dan daftar pemeriksaan. Preview hanya memeriksa format, bukan menjalankan firmware.
- **Backup**: semua file disalin ke `versions/` sebelum setiap compile. Tombol arsip membuat backup kapan saja.
- **Riwayat versi**: daftar backup dan pemulihan. Pemulihan meminta konfirmasi, dan kondisi sekarang dibackup dulu.
- **Serial Monitor**: placeholder. Aktif setelah board terhubung (belum tersedia).

## Yang belum ada

- Upload firmware ke ESP8266.
- Serial monitor dengan data dari board.
- Tes dengan board sungguhan.

## Token GitHub

Compile memerlukan token. Gunakan **fine-grained token** dengan:
- Akses hanya ke repo ini.
- Izin **Contents** dan **Actions**, akses baca dan tulis.

Token hanya disimpan di memori selama aplikasi terbuka, dan tidak pernah ditulis ke disk.

## Membangun APK

Workflow `.github/workflows/android.yml` membangun APK setiap push ke `main`:
1. `flutter create` membuat folder `android/`. Folder itu tidak disimpan di repo.
2. Template `widget_test.dart` dari `flutter create` dihapus.
3. `flutter analyze`, lalu `flutter test`.
4. `flutter build apk --debug`. Hasilnya diunggah sebagai artifact `nic-speed-debug-apk`.

Unduh APK dari tab **Actions**, lalu pasang di Android.

## Workflow firmware

`.github/workflows/firmware-compile.yml` dipicu oleh aplikasi saat tombol Compile ditekan. Input-nya adalah folder proyek, misalnya `projects/tes1`. Build menghasilkan artifact `.bin`.

`.github/workflows/firmware.yml` mengompilasi firmware ESP32 referensi di `firmware/nic_ncp/`. Bagian ini terpisah dari aplikasi.

## Struktur

```
app/                       Aplikasi Flutter (Firmware Studio)
  lib/core/firmware/       Validasi, editor, GitHub client, penyimpanan proyek
  lib/features/firmware/   Layar daftar proyek dan editor
  test/                    Tes validasi .bin dan pemeriksaan sumber
firmware/nic_ncp/          Firmware referensi ESP32 (NCP v1)
backend/                   REST API (tidak dipakai aplikasi ini)
docs/                      Spesifikasi NCP dan checklist tes
.github/                   Workflow CI
```

Backend di Vercel masih ada di repo, tapi aplikasi Firmware Studio tidak memakainya.

## Keamanan

- ESP8266 hanya menerima logika 3,3 V. Jangan hubungkan GPIO langsung ke tegangan 5 V.
- Jangan hubungkan ESP8266 ke rangkaian pengapian atau tegangan tinggi.
- Firmware yang lolos validasi belum tentu aman untuk mesin. Uji di bangku dulu, dengan beban pengganti, sebelum dipakai di mana pun.
- Upload hanya akan aktif setelah validasi lolos, board teridentifikasi, dan pengguna mengonfirmasi.

## Lisensi

- Dependensi pihak ketiga punya lisensinya sendiri. Periksa halaman License masing-masing sebelum rilis publik.
- Jangan memakai nama atau merek pihak ketiga tanpa izin.
