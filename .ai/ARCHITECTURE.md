# Архитектура «Ключницы»

Flutter-приложение; основная платформа — Android (есть заготовки iOS, web,
desktop). Хранение — Hive, шифрование паролей — `encrypt` (AES-256-CBC).

## Запуск

`main.dart` → `Hive.initFlutter()` → `MyApp`:

```
MaterialApp
 ├─ builder: AppLockGate        — замок над навигатором
 └─ home:    StorageGate        — открывает базу и ключ, при ошибке «Повторить»
              └─ KeyRingPage    — список записей и папок
```

До первой разблокировки содержимое не строится вовсе. При повторной
блокировке (30 с в фоне) оно остаётся в дереве, но скрыто (`Offstage`).

## Файлы

- `lib/main.dart` — `MyApp`: тема, язык, локализация, сборка дерева. Пока
  окно первого запуска не пройдено, `home` — `OnboardingPage`, а блокировки нет.
- `lib/pages/onboarding_page.dart` — окно первого запуска: описание, язык,
  тема; «Начать» сохраняет выбор и флаг `onboardingDone`.
- `lib/services/app_prefs.dart` — ключи и значения по умолчанию для
  `SharedPreferences` (тема по умолчанию — тёмная).
- `lib/widgets/app_lock_gate.dart` — `AppLockGate`: экран блокировки
  (телефон или PIN-код), предупреждение «Телефон не защищён», повторная
  блокировка по таймеру; при выключенной защите пропускает сразу.
- `lib/services/security_settings.dart` — `SecuritySettings` (ChangeNotifier):
  защита, способ входа, PIN (хеш, счётчики попыток и паузы) — в
  `flutter_secure_storage`; «Разрешить скриншоты» — в `SharedPreferences`
  (`flutter.allowScreenshots`, читает `MainActivity`).
- `lib/services/pin_hasher.dart` — PBKDF2-HMAC-SHA256 (pointycastle), 120 000
  итераций в отдельном изоляте.
- `lib/widgets/security_scope.dart` — `SecurityScope` над навигатором.
- `lib/widgets/pin_pad.dart` — своя цифровая клавиатура (над навигатором нет
  Overlay для текстового поля).
- `lib/pages/security_settings_page.dart`, `lib/pages/pin_pages.dart` —
  «Безопасность», создание и проверка PIN-кода.
- `lib/services/debug_log.dart`, `lib/pages/debug_log_page.dart` — журнал
  отладки в памяти (500 записей) и его экран.
- `lib/native/native_channel.dart` — `MethodChannel`
  `com.example.keyring/native` (`setSecureScreen`).
- `lib/widgets/storage_gate.dart` — `openStorageDefault()` и `StorageGate`:
  открытие базы, затем ключа; экран ошибки.
- `lib/services/device_authenticator.dart` — `DeviceAuthenticator` (интерфейс,
  подменяется в тестах) и `LocalAuthDeviceAuthenticator` (`local_auth`).
- `lib/services/encryption_service.dart` — ключ в `flutter_secure_storage`,
  перенос старого ключа из `SharedPreferences`; формат шифртекста
  `v2:<iv>:<cipher>`, старый формат без префикса читается с общим IV.
- `lib/services/database_helper.dart` — Hive-боксы `credentials`, `folders`;
  `StorageOpenException` вместо удаления данных.
- `lib/services/backup_service.dart` — формат файла копии: JSON
  `{format: keyring-backup, version: 1, kdf, cipher, data}`, PBKDF2-SHA256
  (300 000 итераций) + AES-256-GCM, AAD `keyring-backup-v1`. `collect` /
  `restore` (слияние папок по названию, пропуск дубликатов).
- `lib/services/backup_files.dart` — `BackupFiles`: сохранить (`file_picker`),
  отправить (`share_plus`, временный каталог), выбрать файл.
- `lib/pages/backup_page.dart` — экран экспорта/импорта.
- `lib/widgets/confirm_identity.dart` — подтверждение личности (PIN или
  телефон) перед опасными действиями.
- `lib/l10n/` — ARB-файлы (ru — шаблон, en) и сгенерированные классы.
- `lib/pages/` — экраны списка, редактирования записи/папки, настроек.
- `android/.../MainActivity.kt` — `FlutterFragmentActivity` (нужна
  `local_auth`); `FLAG_SECURE` по настройке до первого кадра и по каналу.
- `android/app/src/main/res/xml/data_extraction_rules.xml` — запрет бэкапа и
  переноса данных (Android 12+).
- `.github/workflows/ci.yml` — анализ, тесты, APK, пре-релиз `dev`.
- Тестовая сборка: `KEYRING_TEST_BUILD=true` → `applicationId`
  `com.example.keyring.test`, название «keyring (тест)» (`android/app/build.gradle.kts`,
  плейсхолдер `appLabel` в манифесте). Ставится рядом с основной.

## Подводные камни

- Ключ в Android Keystore не переносится на другой телефон и пропадает при
  переустановке. Отсюда запрет бэкапа и `EncryptionKeyMissingException`.
- Системное окно биометрии уводит приложение в фон — `AppLockGate` игнорирует
  смену состояния, пока идёт проверка.
- Hive дублирует ошибку открытия в необработанный `Future` (см. тест
  `database_helper_init_test.dart`).
- `applicationId` — `com.example.keyring`. Менять нельзя без переустановки
  (а значит, потери данных).
