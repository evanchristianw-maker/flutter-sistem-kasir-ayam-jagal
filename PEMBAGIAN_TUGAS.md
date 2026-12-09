# PEMBAGIAN TUGAS APP MOBILE

## Project Sistem Kasir Ayam Jagal

Dokumen ini berisi pembagian tanggung jawab setiap anggota kelompok dalam pengembangan aplikasi mobile Sistem Kasir Ayam Jagal, termasuk fitur dan file Dart yang menjadi tanggung jawab masing-masing anggota.

---

## 1. Daffa

**Tanggung Jawab: Login & Pengelolaan Menu**

### Jobdesk

- [ ] Login
- [ ] Kelola Menu & Harga
- [ ] Daftar Menu (Kasir)

### File Dart

- `lib/screens/login_screen.dart`
- `lib/screens/kelola_menu_screen.dart`
- `lib/screens/menu_screen.dart`
- `lib/models/menu_model.dart`
- `lib/services/auth_service.dart`

---

## 2. Dito

**Tanggung Jawab: Proses Pembayaran Kasir**

### Jobdesk

- [x] Konfirmasi Pembayaran (Kasir)
- [x] Pembayaran Berhasil (Kasir)

### File Dart

- `lib/screens/transaksi_screen.dart`
- `lib/screens/konfirmasi_pembayaran_screen.dart`
- `lib/screens/pembayaran_berhasil_screen.dart`
- `lib/models/transaction_model.dart`

---

## 3. Evan

**Tanggung Jawab: Dashboard Admin & Laporan Penjualan**

### Jobdesk

- [ ] Dashboard Admin
- [ ] Laporan Penjualan

### File Dart

- `lib/screens/dashboard_screen.dart`
- `lib/screens/laporan_screen.dart`

---

## 4. Devora

**Tanggung Jawab: Laporan Keuangan & Rekening Admin**

### Jobdesk

- [ ] Laporan Keuangan
- [ ] Rekening (Admin)

### File Dart

- `lib/screens/laporan_keuangan_screen.dart`
- `lib/screens/rekening_screen.dart`

---

## 5. File Bersama / Integrasi

File berikut digunakan untuk mendukung integrasi dan kebutuhan seluruh fitur aplikasi. Perubahan harus dikoordinasikan bersama.

| File Dart                         | Keterangan                 |
| --------------------------------- | -------------------------- |
| `lib/main.dart`                   | Entry point aplikasi       |
| `lib/app.dart`                    | Konfigurasi utama aplikasi |
| `lib/config/api_config.dart`      | Konfigurasi API backend    |
| `lib/config/app_routes.dart`      | Navigasi antarhalaman      |
| `lib/services/api_service.dart`   | Komunikasi dengan backend  |
| `lib/models/user_model.dart`      | Model data pengguna        |
| `lib/widgets/app_button.dart`     | Komponen tombol reusable   |
| `lib/widgets/app_text_field.dart` | Komponen input reusable    |

---

## 6. File yang Belum Ditentukan Penanggung Jawabnya

File berikut sudah tersedia dalam struktur project, tetapi belum memiliki penanggung jawab berdasarkan pembagian jobdesk saat ini.

- `lib/screens/pengguna_screen.dart`
- `lib/screens/riwayat_screen.dart`

Penanggung jawab kedua file tersebut perlu ditentukan melalui kesepakatan kelompok.

---

## Catatan Pengerjaan

1. Setiap anggota bertanggung jawab atas implementasi, pengujian, dan perbaikan fitur masing-masing.
2. Setiap fitur harus menyesuaikan desain UI/UX yang telah disepakati.
3. Integrasi API backend dilakukan sesuai kebutuhan masing-masing fitur.
4. File bersama harus dikoordinasikan sebelum dilakukan perubahan.
5. Setiap fitur harus diuji sebelum digabungkan ke branch utama.
6. Jika membutuhkan file tambahan, anggota wajib mengoordinasikannya dengan kelompok.
7. Penggabungan kode dilakukan melalui Git agar perubahan setiap anggota dapat dikelola dengan baik.

---

**Project:** Sistem Kasir Ayam Jagal  
**Platform:** Flutter (Mobile Application)
