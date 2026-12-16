import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../services/task_store.dart';
import '../widgets/page_header.dart';
import '../widgets/task_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.viewportWidth,
    required this.store,
    required this.demo,
  });
  final double viewportWidth;
  final TaskStore store;
  final bool demo;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final theme = Theme.of(context);
      final total = store.tasks.length;
      final done = store.completed;
      final fraction = total == 0 ? 0.0 : done / total;
      final wide = viewportWidth >= 900;
      final stats = Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                children: [
                  Text('Progres tugas', style: theme.textTheme.titleMedium),
                  Text(
                    '${(fraction * 100).round()}%',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '$done dari $total selesai',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: fraction,
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
                backgroundColor: theme.colorScheme.secondaryContainer,
              ),
              const SizedBox(height: 12),
              Text(
                viewportWidth >= 1000
                    ? 'Total $total tugas  ·  ${total - done} belum selesai'
                    : '${total - done} belum selesai',
              ),
            ],
          ),
        ),
      );
      final platform = Row(
        children: [
          Icon(
            kIsWeb ? Icons.language : Icons.phone_android,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Platform aktif  ·  ${kIsWeb ? "Web" : defaultTargetPlatform.name}',
              style: theme.textTheme.titleMedium,
            ),
          ),
        ],
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            'UKMC Smart Task',
            demo
                ? 'Perubahan hanya tersimpan selama aplikasi berjalan.'
                : 'Daftar tugas bersama di server.',
            label: demo ? 'DEMO MODE' : 'API • DATA BERSAMA',
          ),
          if (wide)
            Row(
              children: [
                SizedBox(width: (box.maxWidth - 16) / 2, child: stats),
                const SizedBox(width: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        platform,
                        const SizedBox(height: 12),
                        Text(
                          demo
                              ? 'Data contoh hanya tersedia di perangkat ini.'
                              : 'Muat ulang di Tasks untuk melihat perubahan terbaru.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          else ...[
            stats,
            const SizedBox(height: 16),
            platform,
          ],
          const SizedBox(height: 28),
          Text(
            'Tugas terbaru',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                if (total == 0)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Belum ada tugas.'),
                  ),
                for (final (i, task) in store.tasks.take(3).indexed) ...[
                  if (i > 0)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                  TaskCard(task),
                ],
              ],
            ),
          ),
        ],
      );
    },
  );
}
