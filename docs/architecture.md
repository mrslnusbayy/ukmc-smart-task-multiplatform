# Arsitektur UKMC Smart Task

Flutter Android dan Web → PHP REST API melalui HTTPS → Managed MySQL melalui TLS

MySQL menyimpan data terpusat. Hanya layanan PHP yang mengakses database. Kedua klien mengirim permintaan HTTPS dan menerima respons JSON melalui layanan yang sama. Untuk Web, server perlu mengizinkan origin aplikasi melalui CORS jika origin berbeda.

Android dan Web menggunakan satu codebase Dart. Folder models menampung representasi data, services menangani komunikasi API, screens memuat halaman dan widgets memuat komponen bersama.

## Antarmuka responsif

ResponsiveShell memakai LayoutBuilder untuk membaca lebar jendela dalam piksel logis. NavigationBar berubah menjadi NavigationRail mulai 800 piksel. IndexedStack mempertahankan halaman selama pengguna berpindah tab. Dashboard menyandingkan progres dan platform mulai 900 piksel. Mulai 1000 piksel, Dashboard menampilkan total eksplisit dan Tasks memakai dua kolom.

## Sesi dan tugas fase 4A

AppConfig membaca API_BASE_URL dan DEMO_MODE saat kompilasi. Mode standar memerlukan URL HTTPS. AccessScreen memvalidasi kode melalui GET /tasks.php dan meneruskan TaskStore yang sudah terisi ke ResponsiveShell. Putuskan koneksi di About untuk menghapus daftar, menutup klien HTTP dan membuang kode dari sesi. Hanya DEMO_MODE=true yang mengaktifkan InMemoryTaskRepository dan enam tugas contoh.

Dashboard dan Tasks mengamati TaskStore yang sama. Filter disimpan di TasksPage. RestTaskRepository mengirim field formulir saja untuk edit. TaskStatusRepository mendukung PATCH khusus done. Setelah operasi tulis, TaskStore membaca ulang daftar yang diurutkan menurut ID menurun. Jika pembacaan gagal, gunakan Muat ulang untuk mengambil data tanpa mengulang operasi tulis.

TaskApiService mengirim Authorization melalui HTTPS. Server menentukan ID serta created_at dan updated_at dalam ISO 8601. Prioritas memakai Low, Medium atau High, done berupa boolean dan deadline memakai YYYY-MM-DD. Kode akses membuka satu daftar bersama tanpa akun pengguna. Tidak ada sinkronisasi latar belakang. Gunakan tombol muat ulang di Tasks untuk melihat perubahan dari perangkat lain.


## Rilis fase 5

[Web v1](https://ukmc-smart-task-web.wasmer.app) menyajikan aset Flutter dari /public melalui wasmer/static-web-server 2.44.0. Cache-Control no-cache meminta validasi ulang aset. Aplikasi statis tidak memiliki database. [API v6](https://ukmc-smart-task-api-marselinusbayu145.wasmer.app) memakai PHP 8.3.4 dan satu Managed MySQL di fr-roub1. Browser hanya diizinkan dari origin Web tersebut. Respons API memakai Vary: Origin dan Cache-Control: no-store. Autentikasi Bearer berlaku untuk kedua klien tanpa bergantung pada CORS. Gunakan kode bersama hanya untuk data praktikum karena setiap pemegang kode dapat mengubah atau menghapus seluruh tugas.
