# DamberTrack - Sistem Monitoring Budikdamber Berbasis Android & Firebase

DamberTrack adalah aplikasi seluler berbasis Android yang dirancang untuk mendigitalisasi, mengotomatisasi, dan mengintegrasikan pelaporan berkala kualitas air serta perawatan komoditas dalam program Budidaya Ikan dalam Ember (Budikdamber). Platform ini menerapkan arsitektur *Client-Server* terenkapsulasi untuk menghubungkan Warga Pelaksana dengan Koordinator Lapangan secara *real-time*.

Proyek ini diajukan sebagai Tugas Akhir (UAS) pada Matakuliah Pemrograman Bergerak, Program Studi Pendidikan Teknik Informatika, Departemen Teknik Elektronika, Fakultas Teknik, Universitas Negeri Padang (2026).

**Dosen Pengampu:** Dr. Agariadne Dwinggo Samala, S.Kom., M.Pd.T.  
**Disusun Oleh:** Abdul Hafizh Sholihul Maghrib (NIM: 24076108)

---

## 📌 Latar Belakang Masalah

Program pemberdayaan masyarakat melalui Budidaya Ikan dalam Ember (Budikdamber) merupakan solusi strategis dalam menjaga ketahanan pangan di wilayah perkotaan. Namun, pada pelaksanaannya di lapangan, komoditas ini sering kali mengalami kegagalan panen masif akibat tingginya angka mortalitas bibit lele. Faktor utama penyebab masalah ini adalah kelalaian warga dalam memantau parameter kualitas air dan ketidakteraturan jadwal pemberian pakan.

Proses pengawasan konvensional yang mengharuskan koordinator lapangan melakukan inspeksi fisik harian ke ratusan rumah warga dinilai sangat tidak efisien dan tidak terukur. Oleh karena itu, platform DamberTrack hadir sebagai solusi berbasis *mobile client-server* untuk mendigitalisasi, mengotomatisasi, dan mengintegrasikan pelaporan berkala kualitas air dari warga pelaksana menuju dasbor agregasi pengawas secara *real-time*.

---

## 🚀 Fitur Utama Sistem

1. **Multi-Tenant Authentication:** Pemisahan pintu masuk dan hak akses mutlak antara peran "Warga Pelaksana" dan "Koordinator Program" menggunakan Firebase Authentication.
2. **Manajemen Jurnal Digital (CRUD):** Warga dapat melakukan pencatatan harian yang meliputi takaran pakan (gram), kondisi visual air, dan catatan tambahan secara terstruktur.
3. **Early Warning System (EWS):** Pemicuan indikator bahaya visual secara otomatis di beranda warga dan dasbor koordinator apabila parameter air diinput dalam kondisi "Keruh" atau "Berbau".
4. **Isolasi Privasi Data (UID Filtering):** Enkapsulasi keamanan data tingkat tinggi di mana setiap data jurnal diikat dengan User ID (UID) unik, memastikan Warga A tidak dapat membaca atau memodifikasi data milik Warga B.
5. **Menara Pantau Agregat Koordinator:** Dasbor khusus untuk memantau tren perkembangan, kuantitas total ember, total warga binaan, serta akumulasi feed kualitas air krisis secara terpusat tanpa kendala jarak.

---

## 🛠️ Arsitektur & Teknologi

* **Framework Utama:** Flutter SDK
* **Bahasa Pemrograman:** Dart
* **Layanan Backend (BaaS):** Google Firebase
    * **Firebase Authentication:** Manajemen sesi login, akun, dan token keamanan pengguna.
    * **Cloud Firestore:** Database NoSQL berbasis awan untuk penyimpanan data jurnal harian dan data unit ember secara asinkron dan *real-time*.

---

## 💻 Panduan Instalasi & Konfigurasi Lokal

Ikuti langkah-langkah di bawah ini untuk menduplikasi dan menjalankan proyek DamberTrack di lingkungan lokal perangkat Anda:

### 1. Prasyarat Sistem
* Pastikan perangkat Anda telah terinstal Flutter SDK dengan versi stabil minimal v3.x (`flutter --version`).
* Pastikan Android Studio atau VS Code sudah terpasang beserta emulator Android yang aktif.

### 2. Kloning Repositori
Buka Terminal atau Command Prompt, lalu arahkan ke direktori penyimpanan lokal Anda dan jalankan perintah berikut:
```bash
git clone [https://github.com/AbdulHafizh-mp4/dambertrack-app.git](https://github.com/AbdulHafizh-mp4/dambertrack-app.git)
cd dambertrack-app
```

### 3. Mengunduh Dependencies Proyek
Jalankan perintah berikut untuk menginstal seluruh paket pustaka (*library packages*) internal Flutter yang dibutuhkan oleh aplikasi:
```bash
flutter pub get
```

### 4. Konfigurasi Kredensial Firebase (Wajib)
Demi alasan privasi dan keamanan, repositori ini tidak menyertakan berkas kunci akses pangkalan data. Anda harus menghubungkannya dengan proyek Firebase mandiri Anda:
1. Buka [Firebase Console](https://console.firebase.google.com/) dan buat proyek baru (misal: `DamberTrack App`).
2. Aktifkan fitur **Firebase Authentication** dengan metode masuk menggunakan Email/Password.
3. Aktifkan layanan **Cloud Firestore Database** (buat dalam mode pengujian atau sesuaikan aturan keamanannya).
4. Daftarkan aplikasi Android baru di dalam konsol Firebase Anda menggunakan nama paket (*Package Name*) yang selaras dengan file `android/app/build.gradle` milik Anda.
5. Unduh berkas konfigurasi **`google-services.json`** yang diterbitkan oleh Firebase.
6. Salin dan tempatkan berkas `google-services.json` tersebut ke dalam folder proyek lokal Anda pada direktori khusus:  
   `android/app/google-services.json`

### 5. Menjalankan Aplikasi
Hubungkan perangkat Android fisik (aktifkan fitur USB Debugging) atau jalankan Emulator Android Anda, kemudian eksekusi perintah akhir berikut di terminal:
```bash
flutter run
```
