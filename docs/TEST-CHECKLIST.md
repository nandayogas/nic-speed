# Checklist tes Firmware Studio di HP

Pasang APK dari artifact `nic-speed-debug-apk` di run hijau.
Tandai setiap kotak: `[x]` lolos, `[!]` gagal (tulis catatannya).

## 1. Pembukaan

- [ ] Aplikasi langsung terbuka ke daftar proyek.
- [ ] Logo "NIC SPEED" dan subjudul "Firmware Development Studio" tampil.
- [ ] Tombol **Proyek baru** tampil di pojok kanan bawah.

## 2. Proyek

- [ ] Tekan **Proyek baru**, isi nama `tes1`. Editor terbuka dengan kode template.
- [ ] Kembali ke daftar, proyek `tes1` muncul dengan subjudul `ESP8266 · tes1.ino`.
- [ ] Buka lagi `tes1`: kode tetap sama.
- [ ] Nama dengan spasi atau simbol (misalnya `proyek saya!`) otomatis dibersihkan menjadi nama yang valid.

## 3. Editor

- [ ] Kata kunci (`void`, `int`) berwarna biru-cyan.
- [ ] String berwarna oranye. Komentar berwarna abu-abu. Angka berwarna ungu.
- [ ] Chip di kanan atas tab file menampilkan **Valid**.
- [ ] Hapus satu kurung `}`: chip berubah menjadi **Perlu perbaikan**, dan Build Output menulis peringatan dengan nomor baris.
- [ ] Kembalikan kurung: chip kembali **Valid**.
- [ ] Ikon disket menulis "tersimpan" di Build Output.

## 4. File tambahan

- [ ] Tombol **+** di tab file menampilkan dialog nama.
- [ ] Nama `config.h` berhasil ditambahkan dan muncul sebagai tab baru.
- [ ] Nama `ahh` (tanpa ekstensi) ditolak dengan pesan kesalahan.
- [ ] Berpindah antar tab menyimpan perubahan file sebelumnya.

## 5. Compile

- [ ] Tekan **Compile** saat kode punya masalah sintaks: proses dibatalkan dan alasannya tampil di Build Output.
- [ ] Tekan **Compile** saat kode valid: dialog token muncul dengan penjelasan izin yang dibutuhkan.
- [ ] Masukkan token. Status di bar bawah berubah: "Mengirim source", "Compile berjalan", lalu "Status: ...".
- [ ] Setelah 2 sampai 4 menit, Build Output menampilkan "Build successful" dan "Firmware valid".
- [ ] Tab Preview menampilkan ukuran `.bin` dan jumlah segmen.
- [ ] Tombol **Upload** tetap nonaktif.

## 6. Backup dan riwayat

- [ ] Tombol arsip menulis "Backup sumber disimpan" di Build Output.
- [ ] Tombol jam membuka Riwayat versi dengan minimal satu entri.
- [ ] **Pulihkan** menampilkan dialog konfirmasi. **Batal** menutup dialog tanpa mengubah apa pun.
- [ ] Setelah **Pulihkan**, kode kembali sesuai versi yang dipilih.

## 7. Panel bawah

- [ ] Tab Serial Monitor menampilkan "Belum terhubung ke board".
- [ ] Status bar bawah menampilkan "ESP8266 · belum terhubung" dan "115200 bps".

## 8. Keamanan

- [ ] Tombol Upload tidak bisa ditekan.
- [ ] Tidak ada tombol yang mengirim firmware ke hardware.
- [ ] Preview tidak mengklaim firmware sudah berjalan.

## Catatan tes

Tanggal: ______
Versi APK (nomor run): ______
Perangkat (model dan versi Android): ______

Masalah yang ditemukan:
