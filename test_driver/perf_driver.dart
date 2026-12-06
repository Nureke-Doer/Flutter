// Драйвер для integration_test/scroll_performance_test.dart:
// сохраняет таймлайн и сводку по кадрам в папку build/.
import 'package:flutter_driver/flutter_driver.dart' as driver;
import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    if (data == null) return;
    for (final key in ['scroll_today', 'scroll_detail']) {
      final raw = data[key];
      if (raw == null) continue;
      final timeline = driver.Timeline.fromJson(raw as Map<String, dynamic>);
      final summary = driver.TimelineSummary.summarize(timeline);
      await summary.writeTimelineToFile(
        key,
        pretty: true,
        includeSummary: true,
      );
    }
  },
);
