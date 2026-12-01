# Checklist tes NIC SPEED di HP

Tes ini dijalankan di Android dengan APK dari artifact `nic-speed-debug-apk`.
Tandai setiap kotak: `[x]` jika lolos, `[!]` jika gagal (tulis catatannya).

Sebelum mulai: pastikan aplikasi terpasang dan tidak ada controller yang tersambung.

## 1. Pembukaan aplikasi

- [ ] Aplikasi langsung terbuka di Dashboard tanpa layar login.
- [ ] Banner "DEMO / SIMULATION MODE" tampil di bagian atas.
- [ ] Pil status di pojok kanan atas menampilkan "Demo".
- [ ] Logo NIC SPEED tampil di bar atas.
- [ ] Lima tab di bawah tampil: Dashboard, Tuning, Live Data, Koneksi, Pengaturan.

## 2. Dashboard

- [ ] Gauge RPM bergerak dan menampilkan angka RPM.
- [ ] Label sumber di atas gauge menampilkan **DEMO** (bukan SIMULATION).
- [ ] Tile Timing menampilkan "Terkunci", bukan angka.
- [ ] Tile Tegangan menampilkan angka dengan satuan V.
- [ ] Tile Profil aktif menampilkan "Belum ada profil aktif".
- [ ] Ketuk tile Profil aktif, lalu kembali. Aplikasi pindah ke tab Tuning.
- [ ] Tombol **Tuning** membuka tab Tuning.
- [ ] Tombol **Live Data** membuka tab Live Data.
- [ ] Kartu koneksi di dashboard membuka tab Koneksi.

## 3. Tuning Hub

- [ ] Grid menampilkan Ignition Map, Timing Control, Rumble Idle, dan Rumble Pattern.
- [ ] Empat kartu modul menampilkan ikon gembok.
- [ ] Ketuk **Ignition Map**: layar terbuka, grid kosong, tidak ada angka.
- [ ] Ketuk **Timing Control**: layar terkunci, ada daftar syarat, tombol "Terkunci" tidak bisa ditekan.
- [ ] Ketuk **Rumble Idle**: ada kurva bertanda "CONTOH · bukan data motor" dan mode Sport, Racing, Smooth, Custom. Mode tidak bisa dipilih.
- [ ] Ketuk **Rumble Pattern**: status "Belum didukung" tampil.
- [ ] Ketuk **Multiple Profiles**: layar profil terbuka. Tanpa login, muncul pesan gagal memuat (ini diharapkan).
- [ ] Ketuk **Firmware Studio**: daftar proyek terbuka.

## 4. Firmware Studio

### 4a. Proyek
- [ ] Tombol **Proyek baru** membuka dialog nama.
- [ ] Membuat proyek "tes1" membuka editor dengan kode template.
- [ ] Tutup editor, buka lagi proyek yang sama: kode tetap ada.

### 4b. Editor
- [ ] Kata kunci (`void`, `int`) berwarna cyan. String berwarna oranye. Komentar berwarna abu-abu.
- [ ] Tombol **+** di tab file menampilkan dialog nama file.
- [ ] Nama `config.h` berhasil ditambahkan, lalu muncul sebagai tab baru.
- [ ] Nama `ahh` (tanpa ekstensi) ditolak dengan pesan kesalahan.
- [ ] Hapus kurung `}` dari kode: chip berubah menjadi **Perlu perbaikan** dan panel Build Output menampilkan peringatan dengan nomor baris.
- [ ] Kembalikan kurung: chip kembali **Valid**.
- [ ] Tombol simpan (ikon disket) menulis log "tersimpan".

### 4c. Compile
- [ ] Kode dengan masalah sintaks: tombol Compile membatalkan dan menulis alasannya di Build Output.
- [ ] Kode valid: tekan **Compile**, lalu masukkan token GitHub.
- [ ] Dialog token menjelaskan izin yang dibutuhkan dan token disembunyikan.
- [ ] Status di bar bawah berubah: "Compile berjalan", lalu "Status: in_progress", lalu "Mengunduh firmware".
- [ ] Setelah 2 sampai 4 menit, Build Output menampilkan "Build successful" dan "Firmware valid".
- [ ] Tab Preview menampilkan ukuran `.bin` dan jumlah segmen.
- [ ] Tombol **Upload** tetap nonaktif.

### 4d. Riwayat dan backup
- [ ] Tombol arsip menulis "Backup sumber disimpan" di Build Output.
- [ ] Tombol jam membuka Riwayat versi dengan minimal satu entri.
- [ ] Tekan **Pulihkan**: dialog konfirmasi muncul. Batal menutup dialog tanpa mengubah apa pun.
- [ ] Pulihkan benar-benar: kode kembali sesuai versi yang dipilih, dan backup kondisi sekarang tercatat.

### 4e. Panel bawah
- [ ] Tab Serial Monitor menampilkan "Belum terhubung ke board".
- [ ] Status bar bawah menampilkan "ESP8266 · belum terhubung" dan "115200 bps".

## 5. Live Data

- [ ] Gauge RPM dan angka RPM bergerak.
- [ ] Grafik Riwayat RPM berisi garis yang bertambah dari waktu ke waktu.
- [ ] Label sumber menampilkan **DEMO**.
- [ ] Tile Suhu menampilkan angka dengan satuan °C.
- [ ] Tile TPS menampilkan "Tidak tersedia".

## 6. Koneksi

- [ ] Segmen WiFi, Bluetooth, dan USB bisa diganti.
- [ ] Lingkaran status menampilkan "Belum terhubung" dan ikon sesuai segmen.
- [ ] Segmen WiFi: isi alamat `127.0.0.1` dan port `9`, lalu tekan **Periksa jangkauan**. Hasil "Tidak terjawab" tampil (ini diharapkan).
- [ ] Segmen Bluetooth: tekan **Pindai 10 detik**. Izin diminta. Jika ditolak, pesan kesalahan tampil.
- [ ] Segmen USB: tekan **Cari perangkat USB**. Daftar kosong tampil jika tidak ada perangkat (ini diharapkan).
- [ ] Navigasi tetap bisa dipakai saat semua segmen kosong.

## 7. Pengaturan

- [ ] Bagian Mode menampilkan **Demo Mode**.
- [ ] Bagian Identitas menampilkan "Belum diidentifikasi".
- [ ] Tile **Masuk ke server** membuka layar login.
- [ ] Login dengan akun uji berhasil, lalu kembali ke Pengaturan. Tile berubah menjadi **Keluar**.
- [ ] Tile **Keluar** mengembalikan tile ke **Masuk ke server**.

## 8. Keamanan dan batasan

- [ ] Tidak ada tombol yang mengirim perintah ke controller di Demo Mode.
- [ ] Tidak ada angka timing, batas RPM, atau nilai peta pengapian yang tampil sebagai data sungguhan.
- [ ] Tidak ada klaim bahwa firmware sudah berjalan di hardware.
- [ ] Tombol Upload di Firmware Studio tidak bisa ditekan.

## Catatan tes

Tanggal tes: ______
Versi APK (dari nomor run): ______
Tester: ______
Perangkat (model dan versi Android): ______

Masalah yang ditemukan:
