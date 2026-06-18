# DamberTrack - Sistem Monitoring Budikdamber Berbasis Android & Firebase

DamberTrack adalah aplikasi seluler berbasis Android yang dirancang untuk mendigitalisasi, mengotomatisasi, dan mengintegrasikan pelaporan berkala kualitas air serta perawatan komoditas dalam program Budidaya Ikan dalam Ember (Budikdamber). Platform ini menerapkan arsitektur *Client-Server* terenkapsulasi untuk menghubungkan Warga Pelaksana dengan Koordinator Lapangan secara *real-time*.

Proyek ini diajukan sebagai Tugas Akhir (UAS) pada Matakuliah Pemrograman Bergerak, Program Studi Pendidikan Teknik Informatika, Universitas Negeri Padang (2026).

## 🚀 Fitur Utama

1. **Multi-Tenant Authentication:** Pemisahan gerbang masuk dan hak akses mutlak antara peran Warga Pelaksana dan Koordinator Lapangan berbasis Firebase Auth.
2. **Manajemen Jurnal Digital (CRUD):** Fasilitas bagi warga untuk mencatat takaran pakan harian dan kondisi visual air secara berkala.
3. **Early Warning System (EWS):** Pemicuan indikator bahaya visual secara otomatis di beranda warga dan dasbor koordinator jika status kualitas air terdeteksi "Keruh" atau "Berbau".
4. **Isolasi Privasi Data (UID Filtering):** Enkapsulasi data tingkat tinggi menggunakan token sesi UID, memastikan data antarwarga tidak saling bocor.
5. **Menara Pantau Agregat:** Dasbor khusus koordinator untuk memantau statistik total warga, total kolam, dan total indikator krisis tanpa perlu sidak fisik.

## 🛠️ Teknologi yang Digunakan

* **Framework:** Flutter SDK
* **Bahasa Pemrograman:** Dart
* **Database & Backend:** Google Firebase (Cloud Firestore & Firebase Authentication)

## 💻 Panduan Instalasi dan Menjalankan Project

Ikuti langkah-langkah berikut untuk menjalankan prototipe aplikasi DamberTrack di lingkungan lokal Anda:

### 1. Prasyarat (Prerequisites)
* Pastikan Flutter SDK sudah terinstal di perangkat Anda (`flutter --version` minimal v3.x).
* Pastikan Android Studio atau VS Code sudah terpasang beserta emulator Android aktif.

### 2. Kloning Repositori
Buka terminal laptop Anda, lalu jalankan perintah kloning berikut:
git clone https://github.com/AbdulHafizh-mp4/dambertrack-app.git
cd dambertrack-app

### 3. Instalasi Dependencies
Unduh semua paket library internal Flutter yang terdaftar pada file `pubspec.yaml`:
flutter pub get

### 4. Konfigurasi Firebase (Penting)
Aplikasi ini memerlukan berkas kredensial koneksi Firebase. Pastikan Anda telah menaruh file `google-services.json` yang valid ke dalam direktori:
android/app/google-services.json

### 5. Menjalankan Aplikasi
Hubungkan perangkat Android fisik (via USB Debugging) atau aktifkan emulator, kemudian jalankan perintah berikut:
flutter run
