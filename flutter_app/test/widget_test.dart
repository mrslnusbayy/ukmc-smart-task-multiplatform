import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smarttask/main.dart';
import 'package:smarttask/config/app_config.dart';
import 'package:smarttask/widgets/task_card.dart';

Future<void> openApp(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const SmartTaskApp(config: AppConfig(demo: true)));
  await tester.pumpAndSettle();
}

Future<void> navigate(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('Menampilkan halaman awal UKMC Smart Task', (tester) async {
    await openApp(tester, const Size(390, 844));
    expect(find.text('UKMC Smart Task'), findsOneWidget);
    expect(find.text('Tugas terbaru'), findsOneWidget);
    expect(find.text('2 dari 6 selesai'), findsOneWidget);
    expect(find.byType(TaskCard), findsNWidgets(3));
  });
  testWidgets(
    'Tasks tetap aktif saat NavigationBar berubah menjadi NavigationRail',
    (tester) async {
      await openApp(tester, const Size(390, 844));
      await navigate(tester, 'Tasks');
      tester.view.physicalSize = const Size(1200, 800);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<NavigationRail>(find.byType(NavigationRail))
            .selectedIndex,
        1,
      );
      expect(find.text('Daftar tugas'), findsOneWidget);
    },
  );
  for (final size in const [
    Size(320, 568),
    Size(799, 390),
    Size(800, 600),
    Size(899, 768),
    Size(900, 768),
    Size(999, 720),
    Size(1000, 720),
    Size(1440, 900),
  ]) {
    testWidgets('Dashboard → Tasks → About tanpa overflow $size', (
      tester,
    ) async {
      await openApp(tester, size);
      expect(tester.takeException(), isNull);
      expect(
        find.byType(size.width < 800 ? NavigationBar : NavigationRail),
        findsOneWidget,
      );
      expect(
        find.textContaining('Total 6 tugas'),
        size.width >= 1000 ? findsOneWidget : findsNothing,
      );
      final platform = tester.getTopLeft(find.textContaining('Platform aktif'));
      final stats = tester.getTopLeft(find.text('Progres tugas'));
      expect(platform.dx > stats.dx + 150, size.width >= 900);
      await navigate(tester, 'Tasks');
      expect(find.text('Daftar tugas'), findsOneWidget);
      final cards = find.byType(TaskCard);
      expect(cards, findsNWidgets(6));
      expect(
        tester.getTopLeft(cards.first).dy == tester.getTopLeft(cards.at(1)).dy,
        size.width >= 1000,
      );
      await navigate(tester, 'About');
      expect(find.text('Android dan Web'), findsOneWidget);
      await navigate(tester, 'Dashboard');
      expect(find.text('Tugas terbaru'), findsOneWidget);
    });
  }
}
