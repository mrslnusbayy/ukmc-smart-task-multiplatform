# UKMC Smart Task API

Fase 4A menggunakan PHP 8.3 dengan JSON, PDO dan pdo_mysql. Akses bersama menggunakan satu kode untuk seluruh daftar tanpa pemisahan data pengguna. Gunakan data uji saja.

## Menjalankan secara lokal

Dari backend_api, gunakan prefix Homebrew untuk sesi terminal saat ini.

```sh
export PATH="$(brew --prefix php@8.3)/bin:$PATH"
php -r 'print_r(PDO::getAvailableDrivers());'
php tests/run.php
export CORS_ALLOWED_ORIGINS='http://localhost:5000,http://127.0.0.1:5000'
php -S 127.0.0.1:8080 router.php
```

Router membatasi akses ke tasks.php dan health.php. Gunakan router agar file konfigurasi dan schema tidak disajikan sebagai file statis. src/http.php mengatur CORS dan respons, src/TaskValidator.php memvalidasi input, src/task.php menyusun JSON dan config.php membuka PDO dengan sesi UTC.

## Konfigurasi dan schema

.env.example hanya daftar placeholder. PHP membaca environment proses, tanpa pemuat .env. Untuk CRUD, sebelum memulai server, sediakan DB_HOST, DB_PORT aktual, DB_NAME, DB_USERNAME dan DB_PASSWORD dari pengelola database. Jangan simpan rahasia dalam direktori aplikasi. Jalankan schema.sql sekali melalui klien MySQL pada database tujuan yang sudah disetujui. Tabel tasks memakai InnoDB, utf8mb4, ID otomatis, indeks (done, deadline) dan indeks deadline.

CORS_ALLOWED_ORIGINS berisi origin lengkap yang dipisah koma, termasuk skema dan port bila perlu, tanpa path atau slash akhir. Pencocokan persis. Origin tidak terdaftar mendapat 403. OPTIONS yang diizinkan mendapat 204 sebelum koneksi database. Header Content-Type dan Authorization diizinkan. Android native dapat mengirim tanpa Origin. CORS tidak membatasi klien nonbrowser.

## Kontrak HTTP

- GET /health.php mengembalikan 200 untuk API aktif, termasuk jika database belum dikonfigurasi (not_configured). Periksa connected sebelum CRUD. Driver hilang, konfigurasi parsial atau koneksi gagal menghasilkan 503.
- GET /tasks.php mengembalikan 200 dengan data berupa daftar ID menurun.
- POST /tasks.php menghasilkan 201. Judul wajib hingga 255 karakter dan deadline wajib berupa tanggal kalender YYYY-MM-DD. Catatan opsional hingga 65535 byte, null dibaca sebagai string kosong. Prioritas Low, Medium (default) atau High. Server menetapkan done false.
- PATCH /tasks.php?id=1 menghasilkan 200. Kirim minimal satu field yang berubah. done menerima boolean, 0/1 atau string "0"/"1". ID dan timestamp dikelola server. Flutter mengirim hanya field yang dapat ditulis.
- DELETE /tasks.php?id=1 menghasilkan 200 dengan data berisi id. PATCH dan DELETE menerima ID positif hingga 4294967295.

GET /health.php tetap publik. Untuk /tasks.php gunakan Authorization dengan skema Bearer melalui HTTPS. Jangan masukkan kode ke argumen perintah, URL, log atau file. OPTIONS diproses sebelum autentikasi. TASKS_MAINTENANCE harus bernilai 0 agar permintaan tugas dapat diproses. Mode pemeliharaan atau digest yang tidak tersedia menghasilkan 503. Kode hilang atau salah dengan konfigurasi aktif menghasilkan 401. Lihat [prosedur akses bersama](../docs/wasmer-deployment.md#fase-4a-dan-persiapan-4b).

Contoh respons POST yang diharapkan

```json
{"success":true,"message":"Tugas disimpan.","data":{"id":1,"title":"Laporan","note":"","priority":"Medium","deadline":"2026-12-20","done":false,"created_at":"2026-12-16T08:00:00Z","updated_at":"2026-12-16T08:00:00Z"}}
```

Kesalahan memakai success false, message dan data null. Kode 400 berarti JSON rusak, 404 tugas tidak ditemukan, 405 metode tidak didukung, 422 input tidak valid dan 500 kesalahan internal.

## TLS untuk Managed MySQL

Setiap koneksi memerlukan PDO MySQL dengan mysqlnd dan OpenSSL. Konstruktor PDO menerima MYSQL_ATTR_SSL_CIPHER dengan nilai DEFAULT agar mysqlnd meminta TLS. [Wasmer](https://docs.wasmer.io/edge/learn/databases/) menggunakan CA privat yang tidak dapat diverifikasi melalui akar kepercayaan publik. Sesuai panduan Wasmer, MYSQL_ATTR_SSL_VERIFY_SERVER_CERT bernilai false sejak koneksi dibuka. Aplikasi tidak memasang CA pengganti.

TLS mengenkripsi lalu lintas antara klien dan pihak yang menerima koneksi. Tanpa verifikasi sertifikat, identitas server tidak terjamin sehingga perantara aktif dapat menyamar sebagai server. Jika Wasmer menyediakan CA tepercaya untuk klien, prioritaskan verifikasi identitas server.

Segera setelah autentikasi, aplikasi menjalankan `SHOW SESSION STATUS LIKE 'Ssl_cipher'`. Hanya nilai cipher yang tidak kosong mengizinkan pengaturan zona waktu dan akses data. Jika pemeriksaan gagal, aplikasi mencatat pesan generik dan menghentikan permintaan tanpa mencoba ulang melalui plaintext. Pemeriksaan sesi terjadi setelah koneksi dibuka sehingga tidak membuktikan perlindungan tahap autentikasi. Saat integrasi, pastikan server juga mewajibkan TLS.

Tes di tests/database.php menyimulasikan hasil pemeriksaan sesi tanpa menghubungi MySQL. Konfirmasi TLS aktual dan CRUD masih memerlukan pengujian dengan Managed MySQL.

## Wasmer Edge

Dari backend_api, jalankan `wasmer run --net .` untuk pengujian lokal pada localhost:8080. Manifest wasmer.toml mematok php/php@8.3.403 (PHP 8.3.4), memetakan seluruh direktori ini ke /app dan menggunakan router.php. Simpan semua rahasia di luar direktori paket. Pembatasan router hanya mengatur akses HTTP. Periksa isi paket sebelum publikasi.

Untuk fase deployment, gunakan app.yaml.example dengan owner terverifikasi dan scaling single_concurrency. Kemampuan database MySQL pada deployment pertama meminta Wasmer membuat database dan memasok lima variabel DB di atas. Atur CORS_ALLOWED_ORIGINS di environment aplikasi API. Ikuti [langkah deployment dan verifikasi runtime](../docs/wasmer-deployment.md).
