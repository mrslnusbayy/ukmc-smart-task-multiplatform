import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:smarttask/config/app_config.dart';
import 'package:smarttask/main.dart';
import 'package:smarttask/screens/access_screen.dart';
import 'package:smarttask/services/task_api_service.dart';
import 'package:smarttask/services/rest_task_repository.dart';
import 'package:smarttask/services/task_store.dart';
import 'package:smarttask/widgets/responsive_shell.dart';

import 'widget_test.dart' show navigate;

const config = AppConfig(apiBaseUrl: 'https://api.invalid/');
final row = <String, Object>{
  'id': 42,
  'title': 'Server',
  'note': 'note',
  'done': false,
  'priority': 'High',
  'deadline': '2028-02-29',
  'created_at': '2026-12-16T00:00:00Z',
  'updated_at': '2026-12-16T00:00:00Z',
};
http.Response ok(Object data, [int status = 200]) => http.Response(
  jsonEncode({'success': true, 'message': 'ok', 'data': data}),
  status,
);

RestTaskRepository repo(MockClient client) {
  final repository = RestTaskRepository(
    TaskApiService(config, 'fixture', client: client),
  );
  addTearDown(repository.close);
  return repository;
}

void main() {
  test('REST contract, generated fields and partial PATCH', () async {
    final calls = <http.Request>[];
    final r = repo(
      MockClient((q) async {
        calls.add(q);
        return switch (q.method) {
          'GET' => ok([row]),
          'POST' => ok(row, 201),
          'DELETE' => ok({'id': 42}),
          _ => ok({...row, ...jsonDecode(q.body) as Map<String, dynamic>}),
        };
      }),
    );
    final item = (await r.fetchTasks()).single;
    final created = await r.createTask(
      item.copyWith(id: 0, createdAt: DateTime(2000)),
    );
    expect(created.id, 42);
    expect(created.createdAt, item.createdAt);
    await r.updateTask(item.copyWith(title: 'Edit'));
    expect((await r.setDone(item, true)).done, isTrue);
    await r.deleteTask(42);
    expect(calls.map((q) => q.method), [
      'GET',
      'POST',
      'PATCH',
      'PATCH',
      'DELETE',
    ]);
    for (final c in calls) {
      expect(c.headers['Authorization'], 'Bearer fixture');
      expect(
        c.url.toString(),
        'https://api.invalid/tasks.php${calls.indexOf(c) > 1 ? '?id=42' : ''}',
      );
    }
    for (final c in calls.skip(1).take(2)) {
      expect(
        (jsonDecode(c.body) as Map).keys,
        unorderedEquals(['title', 'note', 'priority', 'deadline']),
      );
    }
    expect(jsonDecode(calls[3].body), {'done': true});
  });
  test(
    'refresh failure preserves write outcome and retry only reads',
    () async {
      final calls = <String>[];
      final r = repo(
        MockClient((q) async {
          calls.add(q.method);
          if (q.method == 'POST') return ok(row, 201);
          if (calls.length == 3) return http.Response('', 500);
          return ok([row]);
        }),
      );
      final store = TaskStore(r);
      addTearDown(store.dispose);
      await store.load();
      final save = store.create(store.tasks.first);
      expect(await store.create(store.tasks.first), false);
      expect(await save, false);
      expect(store.error, contains('tersimpan'));
      expect(store.loading, false);
      expect(await store.load(), true);
      expect(calls, ['GET', 'POST', 'GET', 'GET']);
      expect(store.error, isNull);
    },
  );
  test('server reload wins after update and delete', () async {
    var reads = 0;
    final r = repo(
      MockClient((q) async {
        if (q.method == 'GET') {
          return ok(
            ++reads == 3
                ? []
                : [
                    {...row, 'title': 'Read $reads'},
                  ],
          );
        }
        return q.method == 'DELETE' ? ok({'id': 42}) : ok(row);
      }),
    );
    final s = TaskStore(r);
    addTearDown(s.dispose);
    await s.load();
    await s.update(s.tasks.first);
    expect(s.tasks.single.title, 'Read 2');
    await s.delete(42);
    expect(s.tasks, isEmpty);
  });
  for (final status in [400, 401, 403, 404, 405, 422, 500, 503]) {
    test('HTTP $status suppresses raw response', () async {
      final r = repo(MockClient((q) async => http.Response('fixture', status)));
      await expectLater(
        r.fetchTasks(),
        throwsA(
          isA<TaskApiError>().having(
            (e) => e.message,
            'message',
            isNot(contains('fixture')),
          ),
        ),
      );
    });
  }
  test('reject malformed JSON, failed envelopes and invalid rows', () async {
    for (final body in [
      '{',
      '{"success":false,"data":[]}',
      '{"success":true,"data":[{}]}',
    ]) {
      await expectLater(
        repo(MockClient((q) async => http.Response(body, 200))).fetchTasks(),
        throwsA(isA<TaskApiError>()),
      );
    }
  });
  test('network failure and timeout are sanitized', () async {
    for (final client in [
      MockClient((q) async => throw http.ClientException('fixture')),
      MockClient((q) => Completer<http.Response>().future),
    ]) {
      final api = TaskApiService(
        config,
        'fixture',
        client: client,
        timeout: const Duration(milliseconds: 10),
      );
      addTearDown(api.close);
      await expectLater(
        api.request('GET'),
        throwsA(
          isA<TaskApiError>().having(
            (e) => e.message,
            'message',
            isNot(contains('fixture')),
          ),
        ),
      );
    }
  });
  testWidgets('production without HTTPS never starts demo', (t) async {
    expect(const AppConfig().demo, false);
    for (final url in [
      '',
      'http://api.invalid',
      'https://user@api.invalid',
      'https://api.invalid?x=1',
    ]) {
      await t.pumpWidget(SmartTaskApp(config: AppConfig(apiBaseUrl: url)));
      expect(find.textContaining('API_BASE_URL'), findsOneWidget);
      expect(find.byType(ResponsiveShell), findsNothing);
    }
  });
  for (final size in [const Size(320, 568), const Size(1200, 850)]) {
    testWidgets('access, refresh, shared statistics and disconnect $size', (
      t,
    ) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      var reads = 0;
      await t.pumpWidget(
        MaterialApp(
          home: AccessScreen(
            config: config,
            clientFactory: () => MockClient((q) async {
              if (q.headers['Authorization'] != 'Bearer fixture') {
                return http.Response('', 401);
              }
              return ok([
                {...row, 'done': ++reads > 1},
              ]);
            }),
          ),
        ),
      );
      final input = find.byType(TextField);
      expect(t.widget<TextField>(input).obscureText, true);
      await t.tap(find.byTooltip('Tampilkan kode'));
      await t.pumpAndSettle();
      expect(t.widget<TextField>(input).obscureText, false);
      await t.enterText(input, 'wrong');
      await navigate(t, 'Hubungkan');
      expect(find.text('Kode akses tidak valid.'), findsOneWidget);
      await t.enterText(input, 'fixture');
      await navigate(t, 'Hubungkan');
      expect(reads, 1);
      expect(find.text('0 dari 1 selesai'), findsOneWidget);
      final store = t
          .widget<ResponsiveShell>(find.byType(ResponsiveShell))
          .store;
      await navigate(t, 'Tasks');
      await navigate(t, 'Belum (1)');
      await t.tap(find.byTooltip('Muat ulang tugas'));
      await t.pumpAndSettle();
      expect(find.text('Tidak ada tugas untuk filter ini.'), findsOneWidget);
      await navigate(t, 'Dashboard');
      expect(find.text('1 dari 1 selesai'), findsOneWidget);
      await navigate(t, 'About');
      await navigate(t, 'Putuskan koneksi');
      expect(store.tasks, isEmpty);
      expect(t.widget<TextField>(input).controller!.text, isEmpty);
      expect(find.text('Server'), findsNothing);
    });
  }
}
