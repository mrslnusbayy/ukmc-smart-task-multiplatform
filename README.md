# UKMC Smart Task Multi-Platform

**Marselinus Dewadaru Bayu Adeodatus · 2313012**

[Status API](https://ukmc-smart-task-api-marselinusbayu145.wasmer.app/health.php) · [SHA256SUMS.txt](https://github.com/mrslnusbayy/ukmc-smart-task-multiplatform/releases/download/v1.0.0/SHA256SUMS.txt)

Proyek praktikum Pertemuan 15 menggunakan satu aplikasi Flutter untuk Android dan Web. Mode standar memerlukan API HTTPS dan kode akses bersama. Buka [Flutter Web v1](https://ukmc-smart-task-web.wasmer.app) atau pasang [APK Android](https://github.com/mrslnusbayy/ukmc-smart-task-multiplatform/releases/download/v1.0.0/UKMC-Smart-Task.apk). Keduanya memakai [API v6](https://ukmc-smart-task-api-marselinusbayu145.wasmer.app/health.php) dan daftar tugas yang sama. Masukkan kode akses secara privat saat memulai sesi. Tekan ikon muat ulang di Tasks untuk melihat perubahan dari perangkat lain. Untuk mencoba enam tugas lokal tanpa server, aktifkan DEMO_MODE secara eksplisit. Data demo direset saat aplikasi dimulai ulang.

Di Tasks, tekan + untuk menambahkan tugas. Isi judul dan pilih tenggat. Catatan bersifat opsional dan prioritas awal adalah Medium. Gunakan tindakan di setiap kartu untuk mengedit, menandai selesai, membuka kembali, atau menghapus tugas. Filter Semua, Belum, dan Selesai hanya memengaruhi daftar. Dashboard selalu menghitung seluruh tugas.

## Teknologi

Flutter 3.50.1 stable, Dart 3.14.0, Material 3 dan http ^1.6.0. Build Android menggunakan JDK 17, SDK 36, Build Tools 36.0.0 dan NDK 28.2.13676358. Perangkat minimal menggunakan Android API 24.

## Struktur

- `flutter_app/` berisi aplikasi, konfigurasi kedua platform, dan pengujian.
- `flutter_app/lib/` berisi titik masuk, konfigurasi, serta folder models, services, screens dan widgets.
- `backend_api/` berisi layanan PHP, skema dan tes.
- [Arsitektur](docs/architecture.md) menjelaskan integrasi. Lihat [catatan rilis](docs/wasmer-deployment.md#fase-5) untuk deployment dan CORS.
- `submission/apk/`, `submission/screenshots/` dan `submission/demo/` disiapkan untuk berkas pengumpulan.

## Menjalankan aplikasi

Dari root repositori, siapkan dependensi dan lihat perangkat yang tersedia.

```sh
cd flutter_app
flutter pub get
flutter devices
```

Gunakan `flutter run -d chrome --dart-define=DEMO_MODE=true` untuk Web. Untuk Android, aktifkan emulator atau hubungkan perangkat lalu jalankan `flutter run -d <device-id> --dart-define=DEMO_MODE=true` dengan ID dari daftar perangkat.

## Validasi dan build

Jalankan dari folder flutter_app.

```sh
flutter analyze
flutter test
api=https://ukmc-smart-task-api-marselinusbayu145.wasmer.app
flutter build apk --release --dart-define=API_BASE_URL="$api" --dart-define=DEMO_MODE=false
flutter build web --release --dart-define=API_BASE_URL="$api" --dart-define=DEMO_MODE=false
```

APK tersedia di `build/app/outputs/flutter-apk/app-release.apk`. Template masih menggunakan kunci debug untuk pengujian. Hasil Web berada di `build/web/`.


## APK praktikum

`submission/apk/UKMC-Smart-Task.apk` berukuran 50.361.921 byte. Versi 1.0.0 (1) memakai application ID `com.ukmc.smarttask`, minSdk 24, compileSdk dan targetSdk 36, serta izin INTERNET. APK release ditandatangani dengan kunci Android Debug (skema v2) untuk pengujian lokal. Distribusi Play Store memerlukan konfigurasi penandatanganan produksi.

SHA-256 `8beb827407a3bc4195924a713b5a0cd7c7c8c47c8fe19f63cfb3606c4d726559`.

Pada fase 5, ketujuh skenario sinkronisasi Android dan Web publik lulus. Tugas tetap ada setelah Android dimulai ulang dan pengguna masuk kembali. Kedua tugas uji dihapus dan pemeriksaan akhir menemukan nol baris.

## Alur data dan akses

```text
Android APK ─┐
             ├─ Flutter → TaskStore → RestTaskRepository → TaskApiService
Web HTTPS ───┘                                                │ HTTPS JSON
                                                PHP 8.3 tasks.php
                                                              │ PDO / TLS
                                                       MySQL • tasks
```

Mintalah kode kepada pemilik proyek melalui pesan pribadi setelah hak akses dikonfirmasi. Masukkan hanya di layar koneksi dan putuskan koneksi setelah selesai. Jangan menyertakan kode di Git, parameter build atau rekaman. Semua pengguna berbagi satu daftar tanpa pemisahan akun. Gunakan data sintetis. Sinkronisasi memerlukan muat ulang manual.

Wasmer menyajikan hasil build Web melalui [konfigurasi statis](web_hosting/wasmer.toml). API terpisah memakai [skema MySQL](backend_api/schema.sql) dan membatasi origin Web melalui CORS. Untuk pengembangan backend ikuti [panduan PHP](backend_api/README.md) pada database lokal terpisah dan jalankan `php tests/run.php` dari backend_api. Untuk menjalankan Web terhubung dari flutter_app gunakan `flutter run -d chrome --web-port=5000 --dart-define=API_BASE_URL=http://127.0.0.1:8080 --dart-define=DEMO_MODE=false` dengan origin localhost yang diizinkan server lokal.

## Instalasi dan keterbatasan

Unduh APK melalui tautan di atas, cocokkan SHA-256, lalu buka berkas di Android dan ikuti petunjuk pemasangan. APK bertanda tangan debug ini hanya untuk praktikum. Koneksi MySQL menggunakan TLS, tetapi konfigurasi PDO belum memverifikasi sertifikat server.

## Bukti praktikum

Hasil fase sebelumnya mencakup 53/53 tes backend, 38/38 tes Flutter dan nol masalah analisis. Lihat [audit dan rubrik](docs/qa-final.md), [jawaban modul](docs/pertanyaan-pemahaman.md) dan [laporan praktikum](https://github.com/mrslnusbayy/ukmc-smart-task-multiplatform/releases/download/v1.0.0/Laporan-Praktikum-15.pdf).

## Dokumentasi Android dan Web

[Video sinkronisasi (2 menit 13 detik)](https://github.com/mrslnusbayy/ukmc-smart-task-multiplatform/releases/download/v1.0.0/UKMC-Smart-Task-Demo.mp4) memperlihatkan pembuatan tugas di Android, pembaruan status melalui Web, perubahan lebar jendela dan penghapusan dari Android. Rekaman layar tanpa suara ini menggabungkan dua sesi pengambilan gambar. Setelah muat ulang terakhir, kedua aplikasi dan tabel MySQL kembali kosong.

| Android | Web publik |
|---|---|
| <img src="submission/screenshots/android/tasks.png" width="180" alt="Tugas baru di Android"> | <img src="submission/screenshots/web/tasks.png" width="490" alt="Tugas yang sama di Web"> |
| <img src="submission/screenshots/android/selesai.png" width="180" alt="Filter Selesai di Android"> | <img src="submission/screenshots/web/sempit.png" width="310" alt="Filter Selesai pada jendela sempit"> |

Galeri lengkap tersedia di folder [Android](submission/screenshots/android/) dan [Web](submission/screenshots/web/).
