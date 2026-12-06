// Замер скорости локального хранилища (неделя 10).
//
// Запуск: dart run tool/storage_benchmark.dart
//
// Сценарий как в приложении: 5000 отметок в коллекции, экран подписан на
// watch(), пользователь 50 раз подряд ставит отметку. Считаем среднее
// время от записи до получения нового списка подписчиком.
import 'dart:async';
import 'dart:io';

import 'package:habit_study_tracker/data/datasources/local/local_collection.dart';
import 'package:hive_ce/hive.dart';

Future<void> main() async {
  final dir = await Directory.systemTemp.createTemp('bench_');
  Hive.init(dir.path);
  final box = await Hive.openBox<String>('entries');
  final collection = LocalCollection('entries', box);

  const total = 5000;
  await collection.putAll({
    for (var i = 0; i < total; i++)
      'h${i % 20}|$i': {'habitId': 'h${i % 20}', 'date': '$i', 'value': 'done'},
  });

  // 1. Чтение всей коллекции (первый вызов — прогрев).
  collection.readAll();
  final read = Stopwatch()..start();
  for (var i = 0; i < 20; i++) {
    collection.readAll();
  }
  read.stop();

  // 2. Отметка → новый список у подписчика (как при нажатии ✔).
  var waiting = Completer<void>();
  final sub = collection.watch().listen((_) {
    if (!waiting.isCompleted) waiting.complete();
  });
  await waiting.future; // начальное значение
  const toggles = 50;
  final toggle = Stopwatch()..start();
  for (var i = 0; i < toggles; i++) {
    waiting = Completer<void>();
    await collection.put('h0|$i', {
      'habitId': 'h0',
      'date': '$i',
      'value': 'failed',
    });
    await waiting.future;
  }
  toggle.stop();

  stdout
    ..writeln('Записей: $total')
    ..writeln(
      'readAll(): ${(read.elapsedMicroseconds / 20 / 1000).toStringAsFixed(2)} мс',
    )
    ..writeln(
      'Отметка → новый список: '
      '${(toggle.elapsedMicroseconds / toggles / 1000).toStringAsFixed(2)} мс',
    );

  await sub.cancel();
  await Hive.close();
  await dir.delete(recursive: true);
}
