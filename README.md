# POS UMKM

Flutter-based Point of Sale system for small businesses with local persistence, stock management, checkout flow, transaction history, and PDF report export.

## Overview

Project ini dibuat untuk membantu operasional penjualan UMKM secara sederhana tetapi tetap rapi. Aplikasi berjalan sepenuhnya secara lokal menggunakan SQLite, sehingga cocok untuk demo, pembelajaran arsitektur Flutter, maupun pengembangan lanjutan ke aplikasi kasir production-ready.

Fokus utama project:
- Manajemen produk beserta stok, harga beli, harga jual, tanggal beli, dan tanggal kadaluarsa
- Checkout dengan kuantitas item, diskon per transaksi, dan harga nego per item
- Dashboard ringkas untuk memantau penjualan dan profit
- Riwayat transaksi yang tersimpan lokal
- Export laporan stok dan transaksi ke PDF

## Download APK

File APK release sudah disertakan di repository dan bisa diunduh langsung dari link berikut:

- [Download APK](assets/apk/app-arm64-v8a-release.apk)
- Target build: `arm64-v8a`
- Nama file: `app-arm64-v8a-release.apk`

## Key Features

- Dashboard analitik dengan ringkasan penjualan harian, profit harian, penjualan bulanan, dan profit bulanan
- Visualisasi data menggunakan line chart dan bar chart
- CRUD produk dengan dukungan foto dari kamera atau galeri
- Penyimpanan gambar lokal untuk foto produk
- Checkout responsif untuk desktop, tablet, dan mobile
- Validasi stok saat transaksi diproses
- Riwayat transaksi otomatis tersimpan ke database lokal
- Export data produk dan transaksi ke PDF
- State management menggunakan Riverpod

## Tech Stack

- Framework: Flutter
- Language: Dart
- State Management: Riverpod
- Local Database: SQLite (`sqflite`)
- Local File Handling: `path_provider`
- Charts: `fl_chart`
- Image Picker: `image_picker`
- PDF Export: `pdf`, `printing`
- Utilities: `intl`, `dartz`, `equatable`, `collection`

## Architecture

Project ini memakai struktur yang dipisahkan per layer agar logic lebih mudah dirawat:

```text
lib/
|- core/
|- data/
|  |- datasources/
|  |- models/
|  |- repositories/
|- domain/
|  |- entities/
|  |- repositories/
|  |- usecases/
|- presentation/
   |- manager/
   |- pages/
   |- utils/
   |- widgets/
```

Ringkasnya:
- `presentation` menangani UI, provider, dan interaksi user
- `domain` berisi entity, contract repository, dan use case
- `data` menangani implementasi repository, model, dan akses SQLite
- `core` menyimpan shared utilities, formatter, constants, dan error handling

## Main Modules

### 1. Dashboard
- Menampilkan metrik penjualan dan profit
- Menyediakan grafik penjualan mingguan dan profit bulanan
- Membantu reviewer melihat value bisnis aplikasi secara cepat

### 2. Product Management
- Tambah, edit, hapus produk
- Input harga beli, harga jual, stok, tanggal beli, dan expired date
- Upload foto produk dari kamera atau galeri
- Export daftar stok ke PDF

### 3. Checkout
- Pilih produk langsung dari katalog
- Atur jumlah item
- Atur diskon global per transaksi
- Atur harga nego per item
- Hitung subtotal, diskon, total harga, dan total profit otomatis

### 4. Transaction History
- Menyimpan transaksi secara lokal
- Menampilkan total harga, diskon, profit, tanggal, dan waktu transaksi
- Export riwayat transaksi ke PDF

## Screenshots

Folder screenshot sudah disiapkan di `assets/example`.

### App Preview

<p align="center">
  <img src="assets/example/example_1.jpeg" alt="Dashboard" width="30%" />
  <img src="assets/example/example_2.jpeg" alt="Product List" width="30%" />
  <img src="assets/example/example_3.jpeg" alt="Product Form" width="30%" />
</p>

<p align="center">
  <img src="assets/example/example_4.jpeg" alt="Checkout" width="30%" />
  <img src="assets/example/example_5.jpeg" alt="Checkout Cart" width="30%" />
  <img src="assets/example/example_6.jpeg" alt="Transaction History" width="30%" />
</p>

<p align="center">
  <img src="assets/example/example_7.jpeg" alt="Responsive Layout" width="30%" />
</p>

## Database Design

Saat ini aplikasi menggunakan 3 tabel utama:

- `products`
- `transactions`
- `transaction_items`

Relasi utamanya:
- satu transaksi memiliki banyak item transaksi
- satu item transaksi terhubung ke satu produk
- foreign key diaktifkan untuk menjaga integritas data

## How To Run

### Prerequisites

- Flutter SDK terpasang
- Dart SDK sesuai versi Flutter
- Android Studio / VS Code / emulator / device

### Installation

```bash
git clone <repository-url>
cd pos_system
flutter pub get
flutter run
```

## Reviewer Notes

Beberapa hal yang bisa langsung dinilai dari project ini:

- Pemisahan layer `presentation`, `domain`, `data`, dan `core`
- Penggunaan Riverpod untuk state management
- Integrasi SQLite untuk persistence lokal
- Implementasi fitur bisnis inti POS: stok, checkout, transaksi, profit
- Penggunaan package tambahan yang relevan seperti chart, image picker, dan PDF export
- Dukungan layout responsif untuk berbagai ukuran layar

## Future Improvements

- Search dan filter produk
- Detail transaksi yang lebih lengkap
- Authentication dan multi-user role
- Sinkronisasi cloud / backup data
- Unit test dan widget test yang lebih lengkap
- Export laporan dengan rentang tanggal yang lebih fleksibel

## Project Status

Project ini sudah mencakup alur utama aplikasi POS dan cocok dijadikan bahan review, portofolio, atau dasar pengembangan fitur lanjutan.
