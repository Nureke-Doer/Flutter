import 'google_maps_loader_stub.dart'
    if (dart.library.js_interop) 'google_maps_loader_web.dart'
    as impl;

/// В браузере Google Maps работает через JavaScript-скрипт, который надо
/// подключить до показа карты. На Android и iOS ничего не делает.
Future<void> loadGoogleMapsScript(String apiKey) =>
    impl.loadGoogleMapsScript(apiKey);
