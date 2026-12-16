import 'package:material_ui/material_ui.dart';

import '../services/task_store.dart';
import 'task_actions.dart';
import '../screens/about_page.dart';
import '../screens/dashboard_page.dart';
import '../screens/tasks_page.dart';

class ResponsiveShell extends StatefulWidget {
  const ResponsiveShell({super.key, required this.store, this.disconnect});
  final TaskStore store;
  final VoidCallback? disconnect;
  @override
  State<ResponsiveShell> createState() => _ResponsiveShellState();
}

class _ResponsiveShellState extends State<ResponsiveShell> {
  static const items = [
    ('Dashboard', Icons.dashboard_outlined, Icons.dashboard),
    ('Tasks', Icons.assignment_outlined, Icons.assignment),
    ('About', Icons.info_outline, Icons.info),
  ];
  TaskStore get store => widget.store;
  bool get demo => widget.disconnect == null;
  int selected = 0;
  void select(int index) => setState(() => selected = index);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final rail = width >= 800;
        return Scaffold(
          floatingActionButton: selected == 1
              ? FloatingActionButton(
                  tooltip: 'Tambah tugas',
                  onPressed: store.loading
                      ? null
                      : () => TaskActions(store).form(context),
                  child: const Icon(Icons.add),
                )
              : null,
          bottomNavigationBar: rail
              ? null
              : NavigationBar(
                  selectedIndex: selected,
                  onDestinationSelected: select,
                  destinations: [
                    for (final item in items)
                      NavigationDestination(
                        icon: Icon(item.$2),
                        selectedIcon: Icon(item.$3),
                        label: item.$1,
                      ),
                  ],
                ),
          body: SafeArea(
            child: Row(
              children: [
                if (rail) ...[
                  NavigationRail(
                    scrollable: true,
                    selectedIndex: selected,
                    onDestinationSelected: select,
                    labelType: NavigationRailLabelType.all,
                    leading: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Icon(
                        Icons.task_alt,
                        size: 34,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    destinations: [
                      for (final item in items)
                        NavigationRailDestination(
                          icon: Icon(item.$2),
                          selectedIcon: Icon(item.$3),
                          label: Text(item.$1),
                        ),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                ],
                Expanded(
                  child: IndexedStack(
                    index: selected,
                    children: [
                      for (final page in [
                        DashboardPage(
                          viewportWidth: width,
                          store: store,
                          demo: demo,
                        ),
                        TasksPage(
                          viewportWidth: width,
                          store: store,
                          demo: demo,
                        ),
                        AboutPage(disconnect: widget.disconnect),
                      ])
                        SingleChildScrollView(
                          primary: false,
                          child: Center(
                            child: Container(
                              constraints: const BoxConstraints(maxWidth: 1160),
                              width: double.infinity,
                              padding: EdgeInsets.all(rail ? 32 : 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (store.loading)
                                    const LinearProgressIndicator(),
                                  if (store.error != null)
                                    TextButton(
                                      onPressed: store.load,
                                      child: Text('${store.error} Muat ulang'),
                                    ),
                                  KeyedSubtree(
                                    key: ValueKey(page.runtimeType),
                                    child: page,
                                  ),
                                  if (page is TasksPage)
                                    const SizedBox(height: 88),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
