import 'package:material_ui/material_ui.dart';

import '../widgets/page_header.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key, this.disconnect});
  final VoidCallback? disconnect;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topLeft,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 680),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(
            'UKMC Smart Task',
            'Aplikasi manajemen tugas kuliah untuk membantu mahasiswa menentukan prioritas dan memantau tenggat.',
            label: 'TENTANG APLIKASI',
          ),
          if (disconnect != null)
            OutlinedButton.icon(
              onPressed: disconnect,
              icon: const Icon(Icons.logout),
              label: const Text('Putuskan koneksi'),
            ),
          for (final item in [
            ('Versi aplikasi', '1.0.0 (build 1)'),
            ('Platform', 'Android dan Web'),
            ('Teknologi', 'Flutter dan Dart dengan Material 3'),
            (
              'Arsitektur',
              'Satu codebase Flutter untuk kedua platform. Navigasi dan tata letak menyesuaikan lebar layar.',
            ),
            if (disconnect != null)
              (
                'Data bersama',
                'Semua pengguna dengan kode akses berbagi daftar tugas. Kode dihapus saat koneksi diputus.',
              )
            else
              (
                'Data pratinjau',
                'DEMO MODE. Perubahan hanya tersimpan selama aplikasi berjalan dan tidak disinkronkan antarperangkat.',
              ),
          ]) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.$1,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(item.$2, style: Theme.of(context).textTheme.bodyLarge),
                ],
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
