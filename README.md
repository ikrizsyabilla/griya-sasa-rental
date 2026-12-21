
# GRIYA SASA RENTAL

Aplikasi penyewaan baju adat berbasis Flutter untuk membantu pelanggan melakukan pemesanan baju adat Jambi, Jawa, dan Bugis.

## Identitas Proyek

- Mata Kuliah: Pemrograman Mobile
- Kelas: 5C Sistem Informasi
- NIM: 701240063
- Nama: [Isi nama lengkap]
- Platform: Android
- Framework: Flutter
- Database: Firebase Firestore
- Autentikasi: Firebase Authentication

## Fitur Aplikasi

### Pelanggan
1. Login dan registrasi akun.
2. Melihat katalog baju adat.
3. Melihat detail produk.
4. Menambahkan produk ke keranjang.
5. Melakukan checkout penyewaan.
6. Melihat bukti pemesanan.
7. Melihat riwayat transaksi.
8. Mengedit dan menghapus pesanan.

### Admin
1. Login menggunakan akun admin.
2. Mengakses dashboard admin.
3. Melihat daftar pesanan pelanggan.
4. Melihat detail pesanan.
5. Memeriksa data pelanggan dan transaksi.
6. Memperbarui status pesanan.

## Teknologi yang Digunakan

- Flutter dan Dart
- Firebase Authentication
- Cloud Firestore
- Provider
- SQLite (untuk penyimpanan lokal pada platform yang didukung)

## Diagram Alur Sistem

### 1. Alur Pelanggan

```mermaid
flowchart TD
    A([Mulai]) --> B[Buka Aplikasi]
    B --> C[Login atau Registrasi]
    C --> D{Login berhasil?}
    D -- Tidak --> C
    D -- Ya --> E[Halaman Beranda]
    E --> F[Lihat Katalog]
    F --> G[Pilih Baju Adat]
    G --> H[Masukkan ke Keranjang]
    H --> I[Checkout]
    I --> J[Isi Data Penyewaan]
    J --> K[Konfirmasi Pesanan]
    K --> L[Simpan Pesanan]
    L --> M[Bukti Pemesanan]
    M --> N[Riwayat Transaksi]
    N --> O([Selesai])
```

### 2. Alur Admin

```mermaid
flowchart TD
    A([Mulai]) --> B[Buka Aplikasi]
    B --> C[Login Admin]
    C --> D[Verifikasi Firebase]
    D --> E{Role Admin?}
    E -- Tidak --> F[Akses Admin Ditolak]
    E -- Ya --> G[Dashboard Admin]
    G --> H[Lihat Daftar Pesanan]
    H --> I[Pilih Pesanan]
    I --> J[Lihat Detail Pesanan]
    J --> K[Periksa Data Pesanan]
    K --> L[Perbarui Status Pesanan]
    L --> M[Simpan Perubahan]
    M --> N([Selesai])
```

## Dokumentasi Pengujian

Aplikasi telah diuji melalui perangkat Android dan Microsoft Edge.

Pengujian meliputi:
- Login pengguna.
- Tampilan katalog produk.
- Proses pemesanan.
- Checkout.
- Bukti pemesanan.
- Riwayat transaksi.
- Pengelolaan pesanan oleh admin.

## Repository GitHub

https://github.com/ikrizsyabilla/griya-sasa-rental

## Link Video Demonstrasi

[Masukkan link video demonstrasi aplikasi]

## Link APK

[Masukkan link unduh APK aplikasi]
