import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Добавляет на страницу `<script src="https://maps.googleapis.com/...">`
/// и ждёт, пока он загрузится. Ключ не хранится в `web/index.html`,
/// поэтому не попадает в репозиторий.
Future<void> loadGoogleMapsScript(String apiKey) {
  final done = Completer<void>();
  final script = web.HTMLScriptElement()
    ..src = 'https://maps.googleapis.com/maps/api/js?key=$apiKey'
    ..async = true;
  script.onload = ((web.Event _) => done.complete()).toJS;
  script.onerror = ((web.Event _) => done.complete()).toJS;
  web.document.head!.append(script);
  return done.future.timeout(const Duration(seconds: 10), onTimeout: () {});
}
