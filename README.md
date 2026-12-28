# Helpdesk IT (Tiket Bantuan IT) - Kelompok 2

Aplikasi Flutter + SQLite (offline) untuk tugas akhir Pemrograman Mobile.
Versi 5 (v5).

## Fitur utama

**Karyawan (biru)**
- Daftar akun, login, lupa password, logout.
- Buat tiket: judul, deskripsi, kategori, aset, foto dari kamera/galeri (opsional).
- Lihat tiket sendiri, cari, dan filter status.
- Selama tiket masih **Dibuka**: bisa **diubah** atau **dibatalkan**.
- Pantau status Dibuka → Ditangani → Selesai, baca catatan teknisi.
- Lihat data master (baca saja; ketuk kartu untuk detail).

**Teknisi (ungu)**
- Lihat semua tiket, cari, dan filter.
- Buka tiket → **Tangani Tiket** → **Tandai Selesai** (dengan catatan).
- Lihat kontak pelapor (khusus teknisi).
- Tambah, ubah (ketuk kartu), dan hapus kategori serta aset.
- Halaman Ringkasan.

**Semua pengguna (Profil)**
- Ubah profil (nama, email, divisi).
- Tema: **Otomatis** (mengikuti mode gelap di HP), Terang, atau Gelap.
- Lupa password tersedia di layar Login.

## Tipografi

Font **Inter** (dibundel di `assets/fonts`). Semua ukuran huruf memakai skala
`TipeTeks` di `lib/theme/app_theme.dart` (mengacu ke Material Design 3):

| Tingkat | Ukuran | Dipakai untuk |
|---|---|---|
| display | 28 | nama aplikasi di Login, huruf avatar |
| headline | 24 | judul header tab utama, angka data |
| judul | 20 | judul AppBar, judul halaman dan form |
| subjudul | 18 | judul lembar bawah, angka statistik |
| judulKartu | 16 | judul kartu, judul bagian, isi kolom |
| isi | 14 | teks isi |
| isiKecil | 13 | keterangan di bawah judul |
| keterangan | 12 | label kecil dan tanggal (terkecil) |

Ukuran font di pengaturan HP tetap dihormati, dibatasi 100%-130% agar tata letak rapi.

## Isi folder

```
helpdesk_it/
├── setup_mac_linux.sh      persiapan otomatis (macOS/Linux)
├── setup_windows.bat       persiapan otomatis (Windows)
├── .vscode/                konfigurasi Run & Debug VS Code
├── pubspec.yaml            daftar paket + font Inter
├── assets/fonts/           font Inter (lisensi OFL)
└── lib/
    ├── main.dart           titik awal, tema, skala huruf, sesi login
    ├── db/                 database SQLite + data awal (seed)
    ├── models/             model data
    ├── repositories/       semua query + pengecekan hak akses
    ├── services/           sesi login, pilihan tema, kamera/galeri
    ├── theme/              design system (warna role, skala tipografi, grid 8 pt)
    ├── widgets/            komponen bersama (tombol, kartu, header, dll.)
    └── screens/            15 layar aplikasi
```

## Akun bawaan

| Role | Email | Password |
|---|---|---|
| Teknisi (admin) | teknisi@helpdesk.com | admin123 |
| Karyawan | daftar sendiri lewat "Daftar sebagai Karyawan" | - |

Lupa password: masukkan email dan nama lengkap sesuai akun (contoh teknisi:
`teknisi@helpdesk.com` + `Teknisi IT`), lalu buat password baru. Karena aplikasi
offline tanpa server email, verifikasi memakai data akun.

## Langkah di VS Code

### 1. Pasang alat (sekali saja)
1. Flutter SDK **3.35 atau lebih baru**, tambahkan folder `flutter/bin` ke PATH.
2. Android Studio (Android SDK + emulator). Di SDK Manager > SDK Tools centang
   **Android SDK Command-line Tools (latest)**.
3. VS Code + ekstensi **Flutter** (publisher Dart Code). VS Code akan menawarkan
   ekstensi yang disarankan saat folder dibuka; pilih Install.
4. Terminal baru: `flutter doctor` lalu `flutter doctor --android-licenses`.

### 2. Siapkan proyek (sekali saja)
1. Ekstrak zip, buka folder `helpdesk_it` di VS Code (File > Open Folder).
2. Buka terminal VS Code (Ctrl + ` / Cmd + `), lalu jalankan:
   - macOS/Linux: `bash setup_mac_linux.sh`
   - Windows: `.\setup_windows.bat`

   Skrip ini membuat folder `android/` dan `ios/`, menghapus file test contoh,
   menambahkan izin kamera, dan menjalankan `flutter pub get`.

### 3. Jalankan
1. Sambungkan HP (USB debugging aktif) atau jalankan emulator.
2. Pilih perangkat di pojok kanan bawah VS Code.
3. Buka menu Run and Debug, pilih **Helpdesk IT (debug)**, tekan **F5**.
4. Setelah mengubah kode, simpan file: hot reload berjalan otomatis.

### 4. Build APK
```bash
flutter build apk --release
```
Hasil: `build/app/outputs/flutter-apk/app-release.apk`.

### 5. Kerja kelompok lewat GitHub

Repo dibuat oleh Lauren. Setiap anggota meng-upload bagiannya sendiri supaya riwayat
commit tercatat atas nama masing-masing. Urutan: **Lauren -> Naja -> Fatim -> Ninda**.

| Anggota | Bagian | Requirement | File |
|---|---|---|---|
| 1. Lauren | Fondasi & Login | F1, T2, T4 | `pubspec.yaml`, `lib/main.dart`, `lib/db/`, `lib/models/`, `lib/repositories/`, `lib/services/auth_controller.dart`, layar login, register, lupa password, setup script |
| 2. Ninda | Tiket (transaksi) | F3, F4, F6 | `lib/services/photo_service.dart`, `lib/screens/tiket_list_screen.dart`, `tiket_form_screen.dart`, `tiket_detail_screen.dart` |
| 3. Fatim | Data Master | F2 | `lib/screens/data_screen.dart`, `kategori_screen.dart`, `aset_screen.dart`, `divisi_screen.dart` |
| 4. Naja | Tampilan, Ringkasan & Profil | F5, T1, T3 | `lib/theme/`, `lib/services/theme_controller.dart`, `lib/widgets/`, `lib/screens/home_shell.dart`, `ringkasan_screen.dart`, `profil_screen.dart`, `profil_edit_screen.dart` |

Anggota lain menjalankan `git clone <url-repo>`, lalu setup script, setelah keempat bagian
di-merge.

## Pemenuhan requirement

| Kode | Implementasi |
|---|---|
| F1 | Login, register (karyawan), logout, lupa password, ubah profil; role di kolom `users.role` |
| F2 | CRUD Kategori Masalah dan Aset (teknisi); Divisi ditampilkan |
| F3 | Tiket dibuka (karyawan) -> ditangani -> selesai (teknisi), maju satu tahap, ada riwayat |
| F4 | Pencarian tiket dan aset |
| F5 | Halaman Ringkasan (teknisi) |
| F6 | Foto kendala dari kamera/galeri, disimpan, tampil di detail |
| T1 | 15 layar, menu bawah (HP) atau menu samping (tablet) |
| T2 | SQLite (sqflite) |
| T3 | Validasi form, pesan daftar kosong |
| T4 | Sesi login dan tema tersimpan (SharedPreferences) |

## Daftar layar (15)
1. Login 2. Register 3. Lupa Password 4. Daftar Tiket 5. Buat/Ubah Tiket 6. Detail Tiket
7. Data Master 8. Kategori 9. Form Kategori 10. Aset 11. Form Aset 12. Divisi
13. Ringkasan (teknisi) 14. Profil 15. Ubah Profil

## Jika ada error
- Kode ini ditulis tanpa bisa di-compile di lingkungan pembuatnya. Buka panel
  Problems (Ctrl/Cmd + Shift + M), salin pesan error lengkapnya, lalu minta perbaikan.
- Sudah pernah memasang versi lama? Struktur database tidak berubah, data lama tetap
  dipakai. Bila ada masalah data, uninstall aplikasi lalu jalankan lagi.
