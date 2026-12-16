# Audit fase 6 · 16 Desember 2026

Acuan modul halaman 23–24, bagian 29–31. COMPLETE berarti berkas tersedia, PASS menunjukkan pemeriksaan berhasil pada fase yang disebutkan, PENDING berarti hasil belum lengkap dan NOT TESTED berarti pemeriksaan belum dilakukan.

| Rubrik | Implementasi dan bukti | Status |
|---|---|---|
| Satu sumber 15% | flutter_app/lib/main.dart dan pubspec.lock, APK emulator API 37 dan Chrome pada [fase 5](wasmer-deployment.md#fase-5) | PASS fase 5 |
| UI adaptif 15% | widgets/responsive_shell.dart beralih pada 800. screens/dashboard_page.dart dan tasks_page.dart menampilkan statistik dan dua kolom mulai 1000. Uji G dan test/widget_test.dart. Navigasi bawah mendukung penggunaan satu tangan | PASS fase 5 untuk perubahan lebar. Kenyamanan fisik NOT TESTED |
| REST dan database 15% | [Skema](../backend_api/schema.sql), PHP PDO dan MySQL TLS 1.3, pemeriksaan ID 3 | PASS fase 5 |
| CRUD 15% | tasks.php, TaskValidator.php, prioritas Low/Medium/High dan deadline. Filter Semua, Belum dan Selesai. Skenario A–F | PASS fase 5 |
| Sinkronisasi 15% | Android membuat dan menghapus, Web memperbarui, persistensi setelah restart, 7/7 termasuk uji G | PASS fase 5 |
| APK 10% | [Rilis](https://github.com/mrslnusbayy/ukmc-smart-task-multiplatform/releases/download/v1.0.0/UKMC-Smart-Task.apk) diperiksa dengan aapt, apksigner dan shasum. Metadata dan hash di [README](../README.md#apk-praktikum) cocok | PASS fase 6 |
| Web HTTPS 10% | Web v1 HTTP 200, API v6 health.php HTTP 200 | PASS fase 6 |
| Kerapian 5% | [Jawaban](pertanyaan-pemahaman.md) 12/12 COMPLETE. README dan konfigurasi tersedia. Bukti visual tersedia | COMPLETE |

Baseline yang diberikan mencatat backend 53/53, Flutter 38/38 dan analisis bersih. Tes tersebut tidak diulang. Fase 6 menguji tasks.php tanpa autentikasi. GET, POST, PATCH dan DELETE semuanya menghasilkan 401. Permintaan tulis tanpa isi dan tanpa ID. Pada sesi dokumentasi, pemeriksaan langsung MySQL dengan TLS 1.3 menunjukkan nol baris sebelum dan sesudah demonstrasi. Satu tugas sintetis dibuat dan dihapus melalui Android.

## Inventaris akhir

- COMPLETE untuk sumber Flutter, PHP, skema MySQL, konfigurasi hosting, APK dan URL publik.
- [Android](../submission/screenshots/android/) memuat lima PNG dan [Web](../submission/screenshots/web/) memuat tujuh PNG. Keduanya mencakup dashboard, tasks, formulir, selesai dan about. Web juga mencakup tampilan sempit dan daftar kosong.
- [Video](https://github.com/mrslnusbayy/ukmc-smart-task-multiplatform/releases/download/v1.0.0/UKMC-Smart-Task-Demo.mp4) berdurasi 133 detik pada 1920 × 1080, 4 fps, tanpa suara. Dua segmen rekaman langsung disandingkan per platform. Segmen kedua memperlihatkan konfirmasi akhir di Web.
- [Laporan](https://github.com/mrslnusbayy/ukmc-smart-task-multiplatform/releases/download/v1.0.0/Laporan-Praktikum-15.pdf) berisi empat halaman A4 termasuk identitas dan gambar.
- Gunakan berkas yang lolos aturan Git untuk pengumpulan. Konfigurasi lokal dan rahasia tetap di luar paket. APK dan video didistribusikan melalui GitHub Releases.
