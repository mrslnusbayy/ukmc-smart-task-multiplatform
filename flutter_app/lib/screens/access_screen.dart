import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../services/in_memory_task_repository.dart';
import '../services/rest_task_repository.dart';
import '../services/task_api_service.dart';
import '../services/task_store.dart';
import '../widgets/responsive_shell.dart';

class AccessScreen extends StatefulWidget {
  const AccessScreen({super.key, required this.config, this.clientFactory});
  final AppConfig config;
  final http.Client Function()? clientFactory;
  @override
  State<AccessScreen> createState() => _AccessScreenState();
}

class _AccessScreenState extends State<AccessScreen> {
  final code = TextEditingController();
  RestTaskRepository? repository;
  TaskStore? session;
  bool busy = false, hidden = true;
  String? error;

  @override
  void initState() {
    super.initState();
    if (widget.config.demo) {
      session = TaskStore(InMemoryTaskRepository())..load();
    }
  }

  void clearSession() {
    session?.dispose();
    session = null;
    repository?.close();
    repository = null;
    code.clear();
    hidden = true;
    error = null;
  }

  @override
  void dispose() {
    clearSession();
    code.dispose();
    super.dispose();
  }

  Future<void> connect() async {
    if (busy) return;
    final input = code.text.trim();
    if (!RegExp(r'^[A-Za-z0-9._~+/-]+=*$').hasMatch(input)) {
      setState(() => error = 'Masukkan kode akses yang valid.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
      hidden = true;
    });
    repository = RestTaskRepository(
      TaskApiService(
        widget.config,
        input,
        client: widget.clientFactory?.call(),
      ),
    );
    final candidate = TaskStore(repository!);
    final ok = await candidate.load();
    if (!mounted) {
      candidate.dispose();
      return;
    }
    setState(() {
      busy = false;
      if (ok) {
        code.clear();
        session = candidate;
      } else {
        error = candidate.error;
        candidate.dispose();
        repository?.close();
        repository = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (session != null) {
      return ResponsiveShell(
        store: session!,
        disconnect: widget.config.demo
            ? null
            : () {
                ScaffoldMessenger.of(context).clearSnackBars();
                setState(clearSession);
              },
      );
    }
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Icon(
                          Icons.task_alt,
                          size: 36,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'UKMC Smart Task',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (widget.config.tasksUri == null)
                        const Text(
                          'Alamat API belum dikonfigurasi. Gunakan API_BASE_URL HTTPS yang valid.',
                        )
                      else ...[
                        const Text(
                          'Masukkan kode akses untuk membuka daftar tugas bersama. Kode hanya digunakan selama sesi ini.',
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: code,
                          obscureText: hidden,
                          enabled: !busy,
                          enableSuggestions: false,
                          autocorrect: false,
                          autofillHints: null,
                          onSubmitted: (_) => connect(),
                          decoration: InputDecoration(
                            labelText: 'Kode akses',
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              tooltip: hidden
                                  ? 'Tampilkan kode'
                                  : 'Sembunyikan kode',
                              onPressed: busy
                                  ? null
                                  : () => setState(() => hidden = !hidden),
                              icon: Icon(
                                hidden
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),
                        if (error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(
                              error!,
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: busy ? null : connect,
                          child: Text(busy ? 'Menghubungkan…' : 'Hubungkan'),
                        ),
                        if (busy) const LinearProgressIndicator(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
