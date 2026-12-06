// Обычный драйвер для integration-тестов (без замеров):
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/<тест>.dart
import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver();
