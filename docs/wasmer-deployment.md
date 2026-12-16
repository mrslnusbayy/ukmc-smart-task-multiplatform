# UKMC Smart Task — Wasmer Edge, fase 3B hingga 4A

## Hasil deployment awal

Aplikasi [ukmc-smart-task-api](https://ukmc-smart-task-api-marselinusbayu145.wasmer.app/health.php) milik akun pribadi `marselinusbayu145` mulai pada v1. Versi aktif setelah fase 3C adalah v3. URL dasar HTTPS adalah `https://ukmc-smart-task-api-marselinusbayu145.wasmer.app`. Router mengembalikan 404 pada root sehingga pemeriksaan root oleh CLI menghasilkan peringatan. Gunakan /health.php untuk memeriksa layanan.

| Pemeriksaan | Hasil saat verifikasi |
|---|---|
| Runtime | php/php@8.3.403, PHP 8.3.4, PDO MySQL aktif |
| Paket | Privat menurut wasmer package get, dirujuk melalui digest |
| Lokasi dan scaling | fr-roub1, single_concurrency |
| Managed MySQL | Satu database pada aplikasi, engine mysql |
| GET /health.php | HTTP 200, api ok, database connected |
| TLS | Sesi lolos pemeriksaan Ssl_cipher dan SELECT 1 |
| GET, POST, PATCH, DELETE /tasks.php | HTTP 503 dengan pesan pemeliharaan |
| File internal dan jalur lain | HTTP 404 termasuk /config.php, /.env, /.git/config, /src/http.php dan /anything.php |

Koneksi memakai lima variabel DB dari Wasmer dan port aktual. config.php menolak sesi tanpa cipher sebelum menjalankan SQL aplikasi. Status connected membuktikan enkripsi sesi yang diuji. CA privat Wasmer membuat verifikasi identitas server tetap terbatas sesuai [catatan TLS](../backend_api/README.md). Jangan tampilkan konfigurasi koneksi atau keluaran mentah daftar database.

Batas biaya fase ini adalah $0. [Harga Hobby](https://wasmer.io/pricing) mencakup satu database per aplikasi dalam kuota gratis. Deployment tidak meminta pembayaran atau upgrade. CLI tidak mengonfirmasi tagihan aktual akun.

## Prosedur paket terisolasi

Gunakan [CLI Wasmer](https://docs.wasmer.io/edge/cli/) dari root proyek. Periksa identitas, kepemilikan, paket, aplikasi, kuota dan biaya terlebih dahulu. Akun pribadi dapat dipilih sebagai owner tanpa membuat organisasi. Aplikasi sudah ada. Jangan deploy ulang tanpa izin untuk memperbarui aplikasi yang sama.

```sh
wasmer whoami
wasmer app list --all
wasmer app info marselinusbayu145/ukmc-smart-task-api
wasmer package search marselinusbayu145
wasmer deploy --help
stage=$(mktemp -d /tmp/ukmc-phase3b.XXXXXXXX)
python3 docs/stage-phase3b.py "$stage"
```

Prosedur staging terbaru dijelaskan di bagian fase 4A. Jangan deploy langsung dari backend_api.

[Konfigurasi aplikasi](https://docs.wasmer.io/edge/configuration/) memakai package titik. [Kapabilitas MySQL](https://docs.wasmer.io/edge/learn/databases/) meminta database saat deployment pertama. Gunakan kembali database yang sama. Verifikasi versi aktif, satu database, metadata privasi paket, /health.php dan pembatasan jalur melalui HTTPS. Jika provisioning masih berlangsung, batasi pemeriksaan ulang dan jangan membuat database kedua.

## Fase 3C — migrasi Managed MySQL

Gunakan sesi CLI terautentikasi untuk memeriksa owner, aplikasi, versi aktif dan keberadaan tepat satu database. Teruskan hasil JSON database beserta kredensial langsung melalui pipe anonim ke proses PHP lokal. Jangan arahkan keluarannya ke terminal, berkas atau argumen proses. Petakan lima nilai koneksi ke environment proses PHP saja dan gunakan fungsi database() di backend_api/config.php. Hentikan jika pemeriksaan cipher gagal.

1. Periksa SHOW TABLES sebelum perubahan. Database awal kosong.
2. Jika tasks sudah ada, lewati CREATE dan periksa kesesuaian struktur. Hentikan jika ada perbedaan atau tabel yang tidak diharapkan. Jika database kosong, jalankan isi backend_api/schema.sql sekali melalui PDO. Berkas SQL sendiri tidak memiliki IF NOT EXISTS.
3. Periksa SHOW CREATE TABLE tasks dan information_schema.TABLES untuk database aktif. Eksekusi kedua melewati CREATE. Jumlah tabel tetap satu dan jumlah baris awal nol.

Koneksi pemeriksaan langsung memakai TLS 1.3 dengan cipher aktif. Tabel menggunakan InnoDB dengan kolasi utf8mb4_0900_ai_ci. Struktur yang terverifikasi meliputi

| Kolom | Definisi aktual |
|---|---|
| id | INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY |
| title | VARCHAR(255) NOT NULL |
| note | TEXT NULL |
| done | TINYINT(1) NOT NULL DEFAULT 0 |
| priority | ENUM('Low','Medium','High') NOT NULL DEFAULT 'Medium' |
| deadline | DATE NOT NULL |
| created_at | TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP |
| updated_at | TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP |

Indeks tambahan adalah idx_done_deadline (done, deadline) dan idx_deadline (deadline).

## Akses uji dan hasil HTTPS

Paket privat v2 dahulu dibuat dengan opsi --qa. Opsi ini telah dihapus. Mode ini khusus pengujian yang diotorisasi. TASKS_MAINTENANCE tetap 1. Token acak 256 bit hanya berada di memori klien. Hanya digest SHA-256 dikirim melalui stdin ke secret Wasmer UKMC_QA_DIGEST. Salinan tasks.php memeriksa format token, batas waktu 15 menit sejak staging dan hash_equals sebelum membuka database. Token hilang atau salah mendapat 503. CORS hanya mengizinkan origin sintetis https://qa.example.invalid dan header Content-Type serta Authorization. Akses ini tidak menyediakan akun pengguna atau isolasi data.

| Uji langsung | Hasil |
|---|---|
| GET, POST, GET terpisah | 200, 201, 200. Data sintetis ditemukan kembali |
| PATCH empat field, done true, done false | 200 pada ketiganya. Field yang tidak dikirim tetap sama |
| Kontrak TaskItem | ID integer, done boolean, prioritas sesuai enum, tanggal YYYY-MM-DD, kedua timestamp ISO 8601 |
| Persistensi | GET baru dan sesi PDO independen mengonfirmasi perubahan |
| DELETE dan GET | 200, 200. ID hilang dari daftar dan pemeriksaan MySQL |
| PATCH dan DELETE ID yang telah dihapus | 404 |
| JSON rusak, judul kosong, prioritas salah, tanggal kalender mustahil | 400, 422, 422, 422 |
| PUT, preflight diizinkan, origin ditolak | 405, 204, 403 |
| Tanpa token atau token salah | 503 untuk GET, POST, PATCH dan DELETE |
| File internal | 404 untuk config.php, .env, src/http.php, router.php dan schema.sql |

## Pemulihan mode pemeliharaan

Satu baris sintetis dihapus melalui API. Pemeriksaan akhir menunjukkan nol baris dan satu database. Secret uji dihapus dan ketidakhadirannya diverifikasi. Paket privat v3 dibuat kembali tanpa --qa. Token lama ditolak. GET /health.php menghasilkan 200, PHP 8.3.4, pdo_mysql aktif dan database connected.

CLI mengembalikan URL publik yang sama untuk v1, v2 dan v3. URL itu serta https://qjh9imtn8wxj.id.wasmer.app mengembalikan 503 untuk keempat metode tugas tanpa token. Tidak ada URL versi terpisah yang dilaporkan. Jangan aktifkan kembali v2. Pertahankan pemeliharaan hingga autentikasi dan otorisasi pengguna tersedia. Integrasi Flutter belum dilakukan.

## Fase 4A dan persiapan 4B

Fase 4A hanya mengubah proyek lokal. Versi cloud v3 tetap dalam pemeliharaan. Semua langkah cloud berikut untuk fase 4B setelah persetujuan. Jangan membuka versi lama dengan mengubah flag karena v3 belum memiliki pemeriksaan kode permanen.

### Persiapan

1. Periksa owner marselinusbayu145, aplikasi ukmc-smart-task-api, satu database MySQL, fr-roub1, single_concurrency dan kuota Hobby. Hentikan jika target berbeda atau memerlukan biaya.
2. Dari backend_api jalankan php tests/run.php. Bangun dua paket dari sumber yang sama. Guard kini ada di tasks.php dan src/access.php. Tanpa flag 0 atau digest valid, aplikasi menolak akses. Skrip staging hanya menyalin sumber dan mengatur manifest privat. Tidak ada patch autentikasi pada salinan.
3. Dari root proyek, gunakan direktori kosong yang berbeda. Untuk Android saja, hilangkan kedua opsi --origin. Untuk Web, gunakan origin HTTPS persis dari deployment Flutter Web termasuk port bila perlu, tanpa path, wildcard atau slash akhir. Variabel WEB_ORIGIN hanya berisi alamat publik.

```sh
locked=$(mktemp -d /tmp/ukmc-locked.XXXXXXXX)
enabled=$(mktemp -d /tmp/ukmc-enabled.XXXXXXXX)
python3 docs/stage-phase3b.py "$locked" --origin "$WEB_ORIGIN"
python3 docs/stage-phase3b.py "$enabled" --enable-access --origin "$WEB_ORIGIN"
diff -ru "$locked" "$enabled"
```

Pastikan kedua pemindaian lulus. Periksa sepuluh file per paket termasuk dua manifest, empat PHP di runtime dan empat PHP di runtime/src. Hanya nilai TASKS_MAINTENANCE pada app.yaml yang boleh berbeda. Verifikasi paket aktif secara lokal dengan kode uji sementara. Uji 401 tanpa kode dan dengan kode salah, PATCH tanpa ID dengan kode benar harus mencapai validasi 422, OPTIONS harus menerima Authorization dan Content-Type hanya untuk origin yang diizinkan. Jangan lanjutkan jika kontrol ini gagal.

### Aktivasi bertahap

1. Deploy paket terkunci terlebih dahulu dengan perintah berikut dari shell yang sama. Periksa aplikasi yang sudah ada, paket privat, GET /health.php dan 503 pada tugas.

   ```sh
   (cd "$locked" && wasmer deploy --non-interactive --owner marselinusbayu145)
   ```
2. Pada fase 4B, pilih kode acak 32 byte dalam bentuk 64 digit heksadesimal melalui pengelola kata sandi. Bagikan hanya kepada peserta yang berwenang lewat kanal aman. Semua peserta dapat membaca dan mengubah semua tugas. Gunakan terminal privat dengan input tersembunyi dan tanpa pencatatan. Perintah berikut mengirim hanya digest SHA-256 ke secret aplikasi melalui stdin. Pastikan nama secret belum digunakan dan jangan menimpa secret lain.

   ```sh
   python3 - <<'PY'
   import getpass, hashlib, re, subprocess
   code = getpass.getpass("Kode akses baru (input tersembunyi) ")
   if not re.fullmatch("[a-f0-9]{64}", code):
       raise SystemExit("Format kode tidak valid")
   digest = hashlib.sha256(code.encode("ascii")).hexdigest()
   result = subprocess.run(
       ["wasmer", "app", "secret", "import", "--app",
        "marselinusbayu145/ukmc-smart-task-api", "--from-file", "/dev/stdin",
        "--non-interactive", "-f", "env"],
       input=("TASKS_ACCESS_CODE_SHA256=" + digest + "\n").encode(),
       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
   raise SystemExit(result.returncode)
   PY
   ```
3. Hentikan jika impor gagal. Setelah pemeriksaan akses lokal dan paket terkunci lulus, aktifkan paket yang sama dengan flag 0 melalui perintah berikut.

   ```sh
   (cd "$enabled" && wasmer deploy --non-interactive --owner marselinusbayu145)
   ```

4. Periksa ulang 401 tanpa kode dan dengan kode salah, GET terautentikasi 200 dari layar Flutter, health connected, CORS dan 404 untuk file internal. Jangan merekam header Authorization. Jangan mencantumkan kode dalam build, browser storage atau URL.

### Kembali ke pemeliharaan

Deploy ulang direktori "$locked" dengan perintah langkah pertama. Pastikan GET, POST, PATCH dan DELETE pada tugas menghasilkan 503, termasuk dengan kode benar, dan health tetap 200. Periksa semua URL versi yang dilaporkan. Jika kode bocor, cabut digest dan ganti kode sebelum membuka kembali akses.

## Fase 5

Rilis publik memakai akun marselinusbayu145. Frontend [ukmc-smart-task-web v1](https://ukmc-smart-task-web.wasmer.app) menyajikan 41 file hasil build tanpa database. Backend [ukmc-smart-task-api v6](https://ukmc-smart-task-api-marselinusbayu145.wasmer.app) memakai paket privat dan database MySQL yang sama. Konfigurasi ini menggantikan instruksi aktivasi awal di atas. Pertahankan secret yang ada. Jangan menyimpan kode dalam berkas atau parameter build.

Artefak release yang sesuai dengan source dan URL API digunakan kembali. Untuk membuat ulang, jalankan [perintah build](../README.md#validasi-dan-build). Dari root proyek, siapkan paket kosong dan periksa hasil pemindaian sebelum setiap deployment yang disetujui.

```sh
site=$(mktemp -d /tmp/ukmc-web.XXXXXXXX)
python3 docs/stage-web.py "$site"
(cd "$site" && wasmer deploy --non-interactive --owner marselinusbayu145)
```

Pastikan URL dari CLI sama dengan origin di bawah sebelum memperbarui API. Untuk rilis ini, perubahan backend hanya mengganti origin loopback dengan origin publik.

```sh
api_stage=$(mktemp -d /tmp/ukmc-api.XXXXXXXX)
python3 docs/stage-phase3b.py "$api_stage" --enable-access --origin https://ukmc-smart-task-web.wasmer.app
(cd "$api_stage" && wasmer deploy --non-interactive --owner marselinusbayu145)
```

Preflight dari Web mendapat 204 untuk Authorization dan Content-Type, sedangkan origin asing dan http://127.0.0.1:8765 mendapat 403. Permintaan tanpa otorisasi ke tasks.php mendapat 401. Gunakan /health.php untuk memantau API karena root sengaja mengembalikan 404. Aset statis memakai no-cache dan respons API memakai no-store.

Paket Hobby untuk praktikum memakai dua aplikasi dan satu database. Tidak ada upgrade. Bandwidth, CPU dan penyimpanan memiliki batas. Periksa [kuota Wasmer](https://wasmer.io/pricing) dan penggunaan aktual di dashboard sebelum perubahan berikutnya. Lihat juga [panduan situs statis](https://docs.wasmer.io/edge/guides/static-site/), [konfigurasi CDN](https://docs.wasmer.io/edge/guides/cdn/) dan [app.yaml](https://docs.wasmer.io/edge/configuration/).

### Hasil pengujian publik

Pengujian memakai Chrome dengan keamanan browser aktif dan APK release pada emulator Android API 37. Semua aset yang diminta Chrome dimuat melalui HTTPS. Profil Chrome bersih menolak kode salah dengan 401. Pengguna memasukkan kode secara privat. Tidak ada kesalahan CORS, mixed content atau exception aplikasi yang teramati pada sesi uji bersih.

| Skenario | Hasil langsung |
|---|---|
| A | Android membuat UKMC5-81D93A, prioritas High, tenggat 2026-12-30. MySQL memberi ID 3. |
| B | Refresh Web menampilkan tugas yang sama. Setelah Android dihentikan, dibuka kembali dan diautentikasi ulang, tugas tetap ada. |
| C | Web mengubah catatan dan menandai tugas selesai. |
| D | Refresh Android menampilkan catatan baru, status selesai, prioritas dan tenggat yang sama. ID dan waktu pembuatan tetap, waktu pembaruan berubah. |
| E | Android menghapus tugas uji setelah konfirmasi. |
| F | Refresh Web menampilkan nol tugas. Koneksi MySQL independen melalui TLS 1.3 mengonfirmasi nol baris. |
| G | Chrome beralih dari NavigationRail ke NavigationBar tanpa kehilangan filter aktif atau menampilkan overflow. |

Web juga membuat dan menghapus UKMC5-Web-738C. Filter Belum dan Selesai, Dashboard 1 dari 1 selesai, About, refresh dan putus koneksi berhasil. Hanya dua tugas sintetis tadi yang dihapus. ID diverifikasi melalui database karena kartu UI tidak menampilkan ID.

Chrome mengonfirmasi respons GET terautentikasi 200 dan preflight 204 dengan Cache-Control: no-store, Vary: Origin dan tanpa pemakaian cache disk.
