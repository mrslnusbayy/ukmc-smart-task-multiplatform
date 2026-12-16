# Pertanyaan Pemahaman · Pertemuan 15

## 1. Apa perbedaan responsive design dan adaptive design?

Desain responsif menyesuaikan ukuran dan susunan konten, misalnya satu atau dua kolom kartu tugas. Desain adaptif mengganti komponen interaksi, misalnya navigasi bawah menjadi navigasi samping.

## 2. Mengapa NavigationRail lebih sesuai untuk layar besar dibanding NavigationBar?

Di layar lebar, navigasi samping memanfaatkan ruang horizontal dan menyisakan tinggi untuk daftar. ResponsiveShell beralih ke NavigationRail mulai lebar 800 piksel logis.

## 3. Apa fungsi LayoutBuilder?

LayoutBuilder memberikan batas ukuran dari widget induk saat tata letak dihitung. Daftar tugas memakai ruang yang tersedia untuk menentukan lebar kartu.

## 4. Apa fungsi kIsWeb?

kIsWeb menandai apakah aplikasi dikompilasi untuk Web. Gunakan untuk kebutuhan khusus browser. Pemilihan navigasi di proyek ini mengikuti lebar layar.

## 5. Mengapa Android dan Web sebaiknya mengakses REST API yang sama?

Kedua klien memperoleh ID, status dan tenggat dari tabel tasks yang sama serta mengikuti aturan validasi yang sama. Muat ulang mengambil perubahan terbaru.

## 6. Mengapa Flutter Web dapat mengalami CORS error tetapi APK Android tidak mengalami aturan browser yang sama?

Browser memeriksa izin lintas origin, termasuk preflight OPTIONS untuk permintaan dengan header otorisasi. Klien HTTP Android berjalan di luar kebijakan origin browser. Keduanya tetap wajib masuk.

## 7. Apa fungsi --dart-define pada praktikum ini?

Opsi ini menetapkan konfigurasi saat kompilasi. API_BASE_URL menunjuk layanan bersama dan DEMO_MODE memilih antara REST dan data sementara.

## 8. Apa perbedaan output flutter build apk dan flutter build web?

flutter build apk menghasilkan paket yang dipasang di Android. flutter build web menghasilkan kumpulan aset yang disajikan oleh server statis.

## 9. Apa isi utama folder build/web?

Folder ini memuat index.html, skrip bootstrap Flutter, kode aplikasi terkompilasi, aset, ikon dan manifest Web.

## 10. Bagaimana membuktikan bahwa Android dan Web menggunakan database yang sama?

Pada fase 5, Android membuat tugas ID 3. Web memuat dan mengubahnya, lalu Android menerima status baru. ID diperiksa di MySQL. Setelah penghapusan di Android, Web dan tabel sama-sama kosong.

## 11. Mengapa fitur hardware tidak selalu identik pada Android dan Web walaupun menggunakan Flutter?

Plugin bergantung pada API perangkat, implementasi platform dan izin. Misalnya, akses kamera Web bergantung pada dukungan serta izin browser, sedangkan Android memakai izin sistem.

## 12. Mengapa HTTPS penting untuk deployment Web dan API?

HTTPS melindungi kode akses dan data tugas selama transmisi serta membantu memverifikasi server. Browser juga dapat memblokir panggilan HTTP dari halaman HTTPS sebagai konten campuran.
