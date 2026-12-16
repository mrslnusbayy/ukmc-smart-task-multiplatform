import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smarttask/data/demo_tasks.dart';
import 'package:smarttask/models/task_item.dart';
import 'package:smarttask/services/in_memory_task_repository.dart';
import 'package:smarttask/services/task_store.dart';
import 'package:smarttask/widgets/task_card.dart';

import 'widget_test.dart' show openApp, navigate;

void main() {
  final sample = demoTasks().first;
  test('TaskItem JSON dan enam representasi done', () {
    expect(TaskItem.fromJson(sample.toJson()).toJson(), sample.toJson());
    for (final v in [true, false, 1, 0, '1', '0']) {
      expect(
        TaskItem.fromJson({...sample.toJson(), 'done': v}).done,
        [true, 1, '1'].contains(v),
      );
    }
  });
  test('Priority parsing', () {
    for (final p in Priority.values) {
      expect(Priority.parse(p.label), p);
      expect(Priority.parse(p.name), p);
    }
  });
  test('Deadline YYYY-MM-DD dan batas terlambat', () {
    final t = sample.copyWith(deadline: DateTime(2026, 2, 3, 18));
    expect(t.toJson()['deadline'], '2026-02-03');
    expect(t.overdueOn(DateTime(2026, 2, 3, 23)), isFalse);
    expect(t.overdueOn(DateTime(2026, 2, 4)), isTrue);
    expect(t.copyWith(done: true).overdueOn(DateTime(2026, 2, 4)), isFalse);
  });
  group('TaskStore', () {
    late TaskStore store;
    setUp(() async {
      store = TaskStore(InMemoryTaskRepository());
      await store.load();
    });
    tearDown(() => store.dispose());
    test('Create unik dan muat ulang', () async {
      await store.create(sample.copyWith(title: 'Baru'));
      await store.load();
      expect(store.tasks.first.title, 'Baru');
      expect(store.tasks.map((t) => t.id).toSet(), hasLength(7));
    });
    test('Edit tanpa duplikasi', () async {
      await store.update(sample.copyWith(note: 'Edit'));
      expect(store.tasks.first.note, 'Edit');
      expect(store.tasks.length, 6);
    });
    test('Toggle dua arah', () async {
      await store.toggle(sample);
      expect(store.completed, 3);
      await store.toggle(store.tasks.first);
      expect(store.completed, 2);
    });
    test('Delete sampai kosong', () async {
      for (final t in store.tasks) {
        await store.delete(t.id);
      }
      expect(store.tasks, isEmpty);
      expect(store.completed, 0);
    });
    test('Loading, kegagalan dan pemulihan', () async {
      final request = store.delete(-1);
      expect(store.loading, isTrue);
      expect(await request, isFalse);
      expect(store.error, isNotNull);
      expect(store.loading, isFalse);
      await store.load();
      expect(store.error, isNull);
      expect(store.tasks.length, 6);
    });
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  for (final size in const [Size(320, 568), Size(1200, 850)]) {
    testWidgets('Validasi judul dan tenggat $size', (tester) async {
      await openApp(tester, size);
      await navigate(tester, 'Tasks');
      await tap(tester, find.byTooltip('Tambah tugas'));
      expect(find.text('Medium'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, '   ');
      await tap(tester, find.text('Simpan'));
      expect(find.text('Judul wajib diisi'), findsOneWidget);
      expect(find.text('Pilih tenggat terlebih dahulu'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('Filter Belum, Selesai, Semua dan hasil kosong', (tester) async {
    await openApp(tester, const Size(1000, 900));
    await navigate(tester, 'Tasks');
    await navigate(tester, 'Belum (4)');
    expect(find.byType(TaskCard), findsNWidgets(4));
    await navigate(tester, 'Selesai (2)');
    expect(find.byType(TaskCard), findsNWidgets(2));
    for (var i = 0; i < 2; i++) {
      await tap(tester, find.text('Buka kembali').first);
    }
    expect(find.text('Tidak ada tugas untuk filter ini.'), findsOneWidget);
    await navigate(tester, 'Semua (6)');
    expect(find.byType(TaskCard), findsNWidgets(6));
  });
  testWidgets('CRUD lintas halaman, trim dan statistik langsung', (
    tester,
  ) async {
    await openApp(tester, const Size(390, 844));
    await navigate(tester, 'Tasks');
    await tap(tester, find.byTooltip('Tambah tugas'));
    await tester.enterText(find.byType(TextFormField).first, '  Evaluasi  ');
    await tester.enterText(find.byType(TextFormField).last, '  Bab 1  ');
    await tap(tester, find.text('Pilih tenggat'));
    await tap(tester, find.text('Pilih'));
    await tap(tester, find.text('Simpan'));
    expect(find.text('Bab 1'), findsOneWidget);
    await navigate(tester, 'Dashboard');
    expect(find.text('Evaluasi'), findsOneWidget);
    expect(find.text('2 dari 7 selesai'), findsOneWidget);
    await navigate(tester, 'Tasks');
    await tap(tester, find.byTooltip('Edit').first);
    await tester.enterText(find.byType(TextFormField).first, 'Revisi');
    await tap(tester, find.text('Simpan'));
    await tap(tester, find.text('Tandai selesai').first);
    await navigate(tester, 'Dashboard');
    expect(find.text('Revisi'), findsOneWidget);
    expect(find.text('3 dari 7 selesai'), findsOneWidget);
    expect(find.text('43%'), findsOneWidget);
    await navigate(tester, 'Tasks');
    await tap(tester, find.byTooltip('Hapus').first);
    await tap(tester, find.text('Batal'));
    expect(find.text('Revisi'), findsOneWidget);
    await tap(tester, find.byTooltip('Hapus').first);
    await tap(tester, find.text('Hapus'));
    await navigate(tester, 'Dashboard');
    expect(find.text('Revisi'), findsNothing);
    expect(find.text('2 dari 6 selesai'), findsOneWidget);
  });
}
