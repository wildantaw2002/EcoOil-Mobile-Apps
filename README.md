# EcoOil - Platform Daur Ulang Minyak Jelantah ♻️🛢️

**EcoOil** adalah sebuah platform aplikasi mobile terpadu (Mobile App & Backend System) yang dirancang untuk memudahkan masyarakat dalam mengelola dan mendaur ulang minyak goreng bekas (minyak jelantah). Melalui platform ini, pengguna dapat dengan mudah menyerahkan minyak jelantah mereka kepada pengepul (kolektor) yang terverifikasi dan mendapatkan *reward* berupa poin.

Proyek ini terdiri dari dua bagian utama:
1. **`eco_oil`** - Aplikasi Mobile (Frontend) menggunakan **Flutter**.
2. **`eco_oil_backend`** - Sistem Server dan API (Backend) menggunakan **Laravel 11**.

---

## ✨ Fitur Utama

- **Aplikasi Pengguna (User):**
  - **Pickup Request:** Meminta penjemputan minyak jelantah langsung dari rumah.
  - **Drop Points:** Menemukan lokasi *drop point* terdekat untuk mengantar minyak secara mandiri.
  - **Sistem Poin (Reward):** Mengumpulkan poin dari setiap liter minyak jelantah yang disetorkan. Poin ini dapat ditukarkan.
  - **Tracking Order:** Melacak status pesanan secara *real-time* (Pending, Accepted, Completed).
  - **WhatsApp Integration:** Menghubungi agen pengepul secara langsung melalui WhatsApp untuk koordinasi penjemputan.

- **Aplikasi Pengepul (Collector):**
  - **Dashboard Pengepul:** Mengelola pesanan penjemputan (*pickup*) yang masuk.
  - **Update Status:** Mengubah status pengambilan (Menerima atau Menyelesaikan pesanan).

- **Sistem Admin (Backend):**
  - **Filament Admin Panel:** Dashboard manajemen terpusat untuk memantau aktivitas sistem.
  - **Manajemen Data:** Mengelola data pengguna (Admin, Pengepul, User reguler), daftar *drop point*, armada, dan transaksi daur ulang.
  - **RESTful API:** Mendukung komunikasi data yang aman menggunakan *Laravel Sanctum*.

---

## 🛠️ Teknologi yang Digunakan

### Frontend (Mobile App)
- **Framework:** Flutter & Dart
- **State Management / Architecture:** (Standard Flutter Stateful/Stateless)
- **HTTP Client:** `http` package untuk memanggil REST API
- **Local Storage:** `shared_preferences` untuk caching data user

### Backend (API & Admin Panel)
- **Framework:** Laravel 11 (PHP 8.2+)
- **Database:** MySQL
- **Authentication:** Laravel Sanctum (Token-based API Authentication)
- **Admin Dashboard:** Filament PHP v3

---

## 🚀 Panduan Instalasi dan Menjalankan Proyek (Local Development)

### 1. Prasyarat (Prerequisites)
Pastikan Anda sudah menginstal beberapa software berikut:
- **PHP** (Minimal versi 8.2) & **Composer**
- **MySQL** / MariaDB (via XAMPP, Herd, atau DBEngine lainnya)
- **Flutter SDK** (Minimal versi 3.x) & **Dart**
- **Android Studio** atau **VS Code** dengan emulator/device fisik.

---

### 2. Konfigurasi Backend (`eco_oil_backend`)

1. Buka terminal dan masuk ke direktori backend:
   ```bash
   cd eco_oil_backend
   ```
2. Instal dependensi Composer:
   ```bash
   composer install
   ```
3. Salin file environment dan buat *Application Key*:
   ```bash
   cp .env.example .env
   php artisan key:generate
   ```
4. Konfigurasikan koneksi Database di file `.env`. Pastikan Anda sudah membuat database bernama `ecooil` di MySQL:
   ```env
   DB_CONNECTION=mysql
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_DATABASE=ecooil
   DB_USERNAME=root
   DB_PASSWORD=
   ```
5. Jalankan Migrasi dan Database Seeder (untuk membuat tabel dan data dummy awal):
   ```bash
   php artisan migrate:fresh --seed
   ```
6. Jalankan server lokal Laravel:
   ```bash
   php artisan serve
   ```
   *Backend sekarang berjalan di: `http://localhost:8000`*

---

### 3. Konfigurasi Frontend (`eco_oil`)

1. Buka terminal baru (biarkan server backend tetap berjalan) dan masuk ke direktori frontend:
   ```bash
   cd eco_oil
   ```
2. Unduh semua paket/dependencies Flutter:
   ```bash
   flutter pub get
   ```
3. Konfigurasi Endpoint API:
   Buka file konfigurasi API di aplikasi Flutter (biasanya di `lib/services/api_service.dart` atau file konfigurasi URL). Pastikan URL mengarah ke server lokal Anda (misal: `http://10.0.2.2:8000/api` untuk Android Emulator atau `http://localhost:8000/api` untuk iOS/Web).
4. Jalankan aplikasi di emulator atau perangkat fisik:
   ```bash
   flutter run
   ```

---

## 📂 Struktur Direktori Proyek

```text
TA/ (Root Folder)
├── eco_oil/                  # Folder Aplikasi Mobile Flutter
│   ├── android/              # Konfigurasi native Android
│   ├── ios/                  # Konfigurasi native iOS
│   ├── lib/                  # Kode sumber utama Dart/Flutter
│   │   ├── screens/          # Halaman/UI aplikasi (Order, Dashboard, dll)
│   │   ├── widgets/          # Komponen UI yang dapat digunakan ulang
│   │   ├── services/         # Integrasi API backend
│   │   └── theme/            # Pengaturan warna dan tema (AppTheme)
│   └── pubspec.yaml          # Konfigurasi dependensi Flutter
│
└── eco_oil_backend/          # Folder Server Backend Laravel
    ├── app/                  # Logika aplikasi (Controllers, Models)
    ├── config/               # Konfigurasi framework Laravel
    ├── database/             # Migrations dan Seeders (Struktur DB)
    ├── routes/               # Definisi Endpoint API (api.php)
    └── .env                  # Variabel environment (Database, rahasia API)
```

---

## 📝 Lisensi
Proyek ini dibuat untuk keperluan Tugas Akhir (TA) dan juga Berkah Minyak Jelantah.
