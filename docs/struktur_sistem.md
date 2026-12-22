
# STRUKTUR SISTEM APLIKASI GRIYA SASA RENTAL

## 1. Teknologi yang Digunakan

Aplikasi Griya Sasa Rental dikembangkan menggunakan beberapa teknologi berikut:

- Flutter sebagai framework aplikasi.
- Dart sebagai bahasa pemrograman.
- Firebase Authentication untuk autentikasi pengguna.
- Cloud Firestore untuk penyimpanan data pesanan.
- Provider untuk pengelolaan state aplikasi.
- SQLite untuk penyimpanan data lokal pada platform yang mendukung.

## 2. Struktur Folder Aplikasi

### a. Folder models

Digunakan untuk menyimpan model atau struktur data aplikasi, seperti data pesanan dan produk.

### b. Folder screens

Digunakan untuk menyimpan halaman aplikasi, seperti halaman login, beranda, checkout, riwayat transaksi, dan dashboard admin.

### c. Folder services

Digunakan untuk mengelola proses dan layanan aplikasi, seperti autentikasi serta pengelolaan data pesanan.

### d. Folder widgets

Digunakan untuk menyimpan komponen tampilan yang dapat digunakan kembali pada beberapa halaman aplikasi.

### e. Folder assets

Digunakan untuk menyimpan aset aplikasi, seperti gambar logo dan gambar produk.

## 3. Hubungan Sistem dengan Firebase

Firebase Authentication digunakan untuk mengelola proses masuk pengguna. Cloud Firestore digunakan untuk menyimpan dan mengambil data pesanan pelanggan sehingga informasi transaksi dapat ditampilkan kembali pada aplikasi.

## 4. Kesimpulan

Struktur folder dibuat agar kode aplikasi Griya Sasa Rental lebih terorganisasi dan mudah dikembangkan serta dipelihara.
