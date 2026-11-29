# NIC Communication Protocol (NCP) v1

Status: draf untuk ditinjau. Belum diuji dengan hardware NIC.

## 1. Tujuan

NCP adalah protokol untuk controller NIC melaporkan identitasnya ke aplikasi NIC SPEED.
Aplikasi hanya menampilkan field yang benar-benar dilaporkan controller. Field yang tidak dilaporkan tidak ditampilkan.

## 2. Amplop pesan

Setiap pesan berupa JSON dengan bentuk:

```json
{ "v": 1, "type": "HELLO", "id": 1, "payload": { } }
```

| Field   | Tipe    | Keterangan |
|---------|---------|------------|
| v       | integer | Versi protokol. Harus `1` untuk NCP v1. |
| type    | string  | Jenis pesan (lihat bagian 3). |
| id      | integer | ID permintaan. Balasan memakai ID yang sama. |
| payload | object  | Isi pesan. Boleh kosong `{}`. |

Aturan:
- Jika `v` tidak didukung, balasan adalah `ERROR` dengan kode `UNSUPPORTED_VERSION`.
- Pesan yang tidak sesuai bentuknya dibalas dengan `ERROR` kode `BAD_REQUEST`.
- Field tambahan yang tidak dikenal harus diabaikan, supaya versi minor bisa ditambah tanpa memutus kompatibilitas.

## 3. Jenis pesan

### HELLO (aplikasi ke controller)
Payload:
```json
{ "appVersion": "0.1.0", "protocolVersions": [1] }
```

### HELLO_ACK (controller ke aplikasi)
Payload:
```json
{ "protocolVersion": 1, "capabilities": ["identify"] }
```
`capabilities` adalah daftar kemampuan yang didukung controller. Aplikasi hanya memanggil fitur yang ada di daftar ini.

### IDENTIFY (aplikasi ke controller)
Payload kosong `{}`.

### IDENTIFY_RESULT (controller ke aplikasi)
Payload berisi identitas. Semua field bersifat opsional. Yang tidak dilaporkan tidak dikirim.

| Field            | Tipe    | Keterangan |
|------------------|---------|------------|
| manufacturer     | string  | Nama produsen. |
| model            | string  | Model controller. |
| hardwareRevision | string  | Revisi hardware. |
| chipFamily       | string  | Keluarga chip, misalnya `ESP32`. Dilaporkan oleh firmware, bukan ditebak dari koneksi. |
| firmwareVersion  | string  | Versi firmware. |
| protocolVersion  | integer | Versi NCP yang diimplementasi firmware. |
| deviceId         | string  | ID unik perangkat. |
| capabilities     | array   | Daftar kemampuan, sama seperti HELLO_ACK. |

Catatan: status "terverifikasi" tidak dilaporkan controller. Status itu berasal dari library controller di aplikasi, setelah pengujian.

### ERROR (controller ke aplikasi)
Payload:
```json
{ "code": "UNKNOWN_TYPE", "message": "Jenis pesan tidak dikenal" }
```

## 4. Kode error

| Kode                 | Arti |
|----------------------|------|
| UNSUPPORTED_VERSION  | Versi `v` tidak didukung. |
| BAD_REQUEST          | Pesan tidak sesuai format. |
| UNKNOWN_TYPE         | Jenis pesan tidak dikenal. |
| UNKNOWN_COMMAND      | Perintah tidak didukung controller ini. |
| NOT_AUTHORIZED       | Perangkat belum diotorisasi (dipakai mulai fase keamanan). |
| INTERNAL             | Galat di sisi controller. |

## 5. Transport

### 5.1 Wi-Fi (HTTP)
- Aplikasi mengirim amplop JSON dengan `POST /ncp/v1/message`, header `Content-Type: application/json`.
- Controller membalas dengan amplop JSON di body respons, status `200`.
- Port dan alamat IP dimasukkan pengguna. Tidak ada port default yang diasumsikan.
- Timeout yang disarankan: 5 detik.

### 5.2 BLE (GATT)
Layanan dan karakteristik yang dipakai:

| Nama          | UUID                                     | Properti |
|---------------|------------------------------------------|----------|
| Layanan NCP   | `4e490001-0000-4000-8000-00805f9b34fb`   | -        |
| RX (aplikasi → controller) | `4e490002-0000-4000-8000-00805f9b34fb` | write (tanpa respons) |
| TX (controller → aplikasi) | `4e490003-0000-4000-8000-00805f9b34fb` | notify |

UUID di atas adalah UUID khusus untuk spesifikasi ini. Sebelum produksi, UUID perlu didaftarkan secara resmi.

Pemecahan pesan (chunking) untuk MTU terbatas:
- Setiap potongan diawali 1 byte penanda: `0x01` berarti masih ada lanjutan, `0x00` berarti potongan terakhir.
- Sisa byte adalah bagian dari pesan UTF-8.
- Penerima menyusun potongan sampai menerima penanda `0x00`.

Muatan maksimal satu penulisan adalah MTU yang dinegosiasikan dikurangi 3 byte header ATT. Untuk MTU 23, muatan maksimalnya 20 byte, sehingga satu potongan berisi 1 byte penanda dan maksimal 19 byte data.

### 5.3 USB serial
- Port serial dibuka dengan 115200 baud, 8 data bit, 1 stop bit, tanpa paritas.
- Satu amplop JSON per baris, diakhiri karakter `\n`. Tidak ada penanda potongan.
- Controller tidak boleh mencetak teks lain di port ini. Log debug harus dinonaktifkan atau dikirim ke port lain.
- Aplikasi meminta izin akses USB dari sistem sebelum port dibuka.

## 6. Alur handshake

1. Aplikasi membuka koneksi transport.
2. Aplikasi mengirim `HELLO`. Controller membalas `HELLO_ACK` atau `ERROR`.
3. Aplikasi mengirim `IDENTIFY`. Controller membalas `IDENTIFY_RESULT` atau `ERROR`.
4. Aplikasi menampilkan identitas yang diterima, dengan label bahwa sumbernya adalah controller.

## 7. Keamanan (belum termasuk di v1)

NCP v1 **tidak** mengenkripsi pesan dan tidak memiliki otorisasi. Artinya:
- Siapa pun di jaringan atau di jangkauan BLE yang sama bisa membaca identitas perangkat.
- Pesan konfigurasi belum didefinisikan di v1, sehingga risiko ini belum berdampak pada pengaturan mesin.

Fase berikutnya (NCP v2) menambahkan pairing, otorisasi `NOT_AUTHORIZED`, dan penandatanganan pesan. Sampai itu selesai, perangkat tidak boleh dipakai untuk mengubah parameter apa pun.

## 8. Versioning

- Kenaikan `v` berarti perubahan yang tidak kompatibel.
- Penambahan field atau jenis pesan baru tanpa mengubah `v` harus kompatibel mundur.
