// Неделя 10: замер плавности прокрутки на настоящем устройстве.
//
// Запуск (телефон подключён по USB или запущен эмулятор):
//   flutter drive --profile \
//     --driver=test_driver/perf_driver.dart \
//     --target=integration_test/scroll_performance_test.dart
//
// Результат — build/scroll_detail.timeline_summary.json: среднее и 90-й
// процентиль времени построения кадра, число пропущенных кадров.
// Запустите до и после оптимизации и сравните (README → неделя 10).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_study_tracker/main.dart' as app;
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('прокрутка экранов «Сегодня» и деталей привычки', (tester) async {
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Первый запуск — экран входа: работаем как гость.
    final guest = find.byKey(const Key('guestButton'));
    if (guest.evaluate().isNotEmpty) {
      await tester.tap(guest);
      await tester.pumpAndSettle();
    }

    final list = find.byType(Scrollable).first;
    await binding.traceAction(() async {
      for (var i = 0; i < 3; i++) {
        await tester.fling(list, const Offset(0, -600), 2000);
        await tester.pumpAndSettle();
        await tester.fling(list, const Offset(0, 600), 2000);
        await tester.pumpAndSettle();
      }
    }, reportKey: 'scroll_today');

    // Детали первой привычки: календарь, тепловая карта, таблица.
    await tester.tap(find.text('Привычки').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();
    final details = find.byType(Scrollable).first;
    await binding.traceAction(() async {
      for (var i = 0; i < 3; i++) {
        await tester.fling(details, const Offset(0, -800), 2500);
        await tester.pumpAndSettle();
        await tester.fling(details, const Offset(0, 800), 2500);
        await tester.pumpAndSettle();
      }
    }, reportKey: 'scroll_detail');
  });
}
