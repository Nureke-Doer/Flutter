// Сводка покрытия тестами (недели 12–13).
//
//   flutter test --coverage
//   dart run tool/coverage.dart --min 40
//
// Читает coverage/lcov.info, не учитывает сгенерированный код
// (*.g.dart, lib/l10n/generated), печатает покрытие по слоям и общее.
// Если общее покрытие ниже --min, завершается с кодом 1 — так CI
// «краснеет», когда тестов становится мало.
import 'dart:io';

void main(List<String> args) {
  final minIndex = args.indexOf('--min');
  final min = minIndex == -1 ? 0.0 : double.parse(args[minIndex + 1]);
  final file = File('coverage/lcov.info');
  if (!file.existsSync()) {
    stderr.writeln('Нет coverage/lcov.info — сначала flutter test --coverage');
    exit(2);
  }

  final hit = <String, int>{};
  final found = <String, int>{};
  String? current;
  for (final line in file.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      final path = line.substring(3).replaceAll(r'\', '/');
      final generated =
          path.endsWith('.g.dart') || path.contains('lib/l10n/generated/');
      current = generated ? null : path;
    } else if (current != null && line.startsWith('DA:')) {
      final parts = line.substring(3).split(',');
      final group = _group(current);
      found[group] = (found[group] ?? 0) + 1;
      if (int.parse(parts[1]) > 0) hit[group] = (hit[group] ?? 0) + 1;
    }
  }

  final totalFound = found.values.fold(0, (a, b) => a + b);
  final totalHit = hit.values.fold(0, (a, b) => a + b);
  final total = totalFound == 0 ? 0.0 : totalHit * 100 / totalFound;

  final out = StringBuffer()
    ..writeln('| Слой | Строк | Покрыто | % |')
    ..writeln('|---|---:|---:|---:|');
  for (final group in found.keys.toList()..sort()) {
    final f = found[group]!;
    final h = hit[group] ?? 0;
    out.writeln('| $group | $f | $h | ${(h * 100 / f).toStringAsFixed(1)} |');
  }
  out.writeln(
    '| **Всего** | **$totalFound** | **$totalHit** | '
    '**${total.toStringAsFixed(1)}** |',
  );
  stdout.write(out);

  // В GitHub Actions таблица попадает на страницу запуска.
  final summary = Platform.environment['GITHUB_STEP_SUMMARY'];
  if (summary != null) {
    File(
      summary,
    ).writeAsStringSync('## Покрытие тестами\n\n$out\n', mode: FileMode.append);
  }

  if (total < min) {
    stderr.writeln('Покрытие ${total.toStringAsFixed(1)}% меньше порога $min%');
    exit(1);
  }
}

/// lib/presentation/screens/x.dart → presentation/screens.
String _group(String path) {
  final i = path.indexOf('lib/');
  final parts = (i == -1 ? path : path.substring(i + 4)).split('/');
  if (parts.length <= 1) return 'lib';
  return parts.length == 2 ? parts.first : '${parts[0]}/${parts[1]}';
}
