# Неделя 14 — публикация: пошаговая инструкция

Код уже готов к релизу: подпись из `key.properties`, обфускация, R8,
иконка, splash, Crashlytics, AAB в CI. Ниже то, что делается **вашими
руками** (ключи, аккаунты), по шагам.

## 1. Версия

`pubspec.yaml` → `version: 1.0.0+14`: `1.0.0` — версия для пользователей
(versionName), `14` — номер сборки (versionCode). Для каждой новой загрузки
в Google Play номер после `+` нужно увеличивать.

## 2. Ключ подписи (keystore)

Создаётся один раз и хранится в надёжном месте. Если его потерять, обновить
приложение в Google Play будет нельзя.

```bash
keytool -genkey -v -keystore upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Положите `upload-keystore.jks` в `android/app/` и создайте
`android/key.properties`:

```properties
storeFile=upload-keystore.jks
storePassword=<пароль хранилища>
keyAlias=upload
keyPassword=<пароль ключа>
```

Оба файла в `.gitignore`: в репозиторий они **не попадут**. Без
`key.properties` release-сборка подписывается отладочным ключом
(`android/app/build.gradle.kts`, `hasReleaseKey`).

### Подпись в CI (по желанию)

GitHub → Settings → Secrets and variables → Actions → New repository secret:

| Секрет | Значение |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | `base64 -w0 upload-keystore.jks` (на Windows: `certutil -encode`) |
| `ANDROID_KEYSTORE_PASSWORD` | пароль хранилища |
| `ANDROID_KEY_ALIAS` | `upload` |
| `ANDROID_KEY_PASSWORD` | пароль ключа |

Тогда CI сам соберёт подписанные APK и AAB (job «Сборка Android»).

## 3. Сборка

```bash
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
flutter build apk --release --obfuscate --split-debug-info=build/symbols
```

- `--obfuscate` переименовывает классы и методы Dart: код труднее разобрать.
- `--split-debug-info` складывает символы в `build/symbols`. Без них стек
  ошибки обфусцированной сборки не прочитать:
  `flutter symbolize -i <стек.txt> -d build/symbols/app.android-arm64.symbols`.
- Готовые файлы: `build/app/outputs/bundle/release/app-release.aab`
  и `build/app/outputs/flutter-apk/app-release.apk`.
  Их же собирает CI (Actions → Artifacts / Releases).

## 4. Иконка и splash

Исходники лежат в `assets/icon/`, настройки — в `pubspec.yaml`
(`flutter_launcher_icons`, `flutter_native_splash`). После замены картинки:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## 5. Firebase Crashlytics

1. Подключите проект Firebase: `flutterfire configure` (README → неделя 8).
   Команда сама добавит Gradle-плагины Crashlytics.
2. Соберите release и установите на телефон.
3. «Профиль → Настройки → **Отправить тестовый отчёт Crashlytics**»
   (нефатальная ошибка) или «**Тестовый сбой**» (приложение закроется).
   Откройте приложение снова: отчёт появится в Firebase Console →
   Crashlytics через 1–5 минут.
4. Чтобы стек обфусцированной сборки был читаемым:
   ```bash
   firebase crashlytics:symbols:upload --app=<Firebase App ID> build/symbols
   ```

Сделайте скриншот консоли Crashlytics с тестовым отчётом для сдачи.

## 6. Google Play Console (internal testing)

1. https://play.google.com/console → **Create app**: название, язык ru,
   «Приложение», «Бесплатное».
2. **Testing → Internal testing → Create new release** → загрузите
   `app-release.aab` → примечания к выпуску → **Save → Review → Rollout**.
3. **Testers**: список email тестировщиков → ссылка-приглашение.
4. **Store listing**: тексты из [`docs/store/listing.md`](store/listing.md),
   иконка `docs/store/icon_512.png`, баннер `docs/store/feature_graphic.png`,
   скриншоты из `docs/store/screenshots/`.
5. **App content**: политика конфиденциальности
   (`https://nureke-doer.github.io/Flutter/privacy.html` — страница
   собирается вместе с web-версией), анкета Data safety (таблица в
   `listing.md`), рейтинг контента, целевая аудитория (18+ или 13+), реклама — нет.

### Если аккаунта разработчика нет

Сдаётся пакет: подписанный AAB + `docs/store/` (описание, графика,
скриншоты, политика) + раздача тестировщикам через Firebase App Distribution:

```bash
firebase appdistribution:distribute build/app/outputs/flutter-apk/app-release.apk \
  --app <Firebase Android App ID> \
  --groups "testers" \
  --release-notes "Версия 1.0.0: привычки, цели, карта мест, фотодневник"
```

(или Firebase Console → App Distribution → перетащить APK → добавить
тестировщиков по email).

## 7. App Store (кратко, без загрузки)

1. Аккаунт Apple Developer Program (99 $ в год) и Mac с Xcode.
2. `flutterfire configure` для iOS; ключ Google Maps — в Info.plist
   (`GMSApiKey`).
3. Xcode → Runner → Signing & Capabilities: Team, Bundle ID
   `kz.almau.habitStudyTracker`, возможности Push Notifications и
   Background Modes → Remote notifications (для FCM нужен APNs-ключ,
   загруженный в Firebase).
4. App Store Connect → My Apps → «+» → новое приложение с тем же Bundle ID.
5. `flutter build ipa --obfuscate --split-debug-info=build/symbols` →
   загрузка через Transporter или Xcode → Organizer.
6. TestFlight → внутренние тестировщики → после проверки — **Submit for
   Review** со скриншотами (6,7" и 5,5"), описанием, политикой
   конфиденциальности и ответами App Privacy.
