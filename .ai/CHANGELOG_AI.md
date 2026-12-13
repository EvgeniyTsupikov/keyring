# Журнал работы AI

## 2026-12-13 03:09 CET — Claude: экспорт и импорт через файл

- Настройки → Резервная копия: экспорт в зашифрованный файл `.keyring`
  (AES-256-GCM, PBKDF2-SHA256 300 000 итераций, пароль ≥ 8 символов) с
  подтверждением личности; «Сохранить на устройстве» или «Отправить».
- Импорт только добавляет: дубликаты пропускаются, папки объединяются по
  названию. Файл больше 50 МБ не читается.
- Зависимости: `file_picker` 13 (MIT), `share_plus` 13 (BSD-3), `path_provider`
  (BSD-3) — совместимы с GPL-3.0. `file_picker` 11 на AGP 9 не подключал
  Kotlin-плагин (сборка APK падала: нет `FilePickerPlugin`), поэтому
  `file_picker` → 13, `share_plus` → 13, `package_info_plus` 8 → 10.
- Тесты: backup_service (шифрование, неверный пароль, повреждённый и чужой
  файл, восстановление, повторный импорт), backup_page (в т. ч. слишком
  большой файл). Версия 1.1.0+5.

## 2026-12-13 00:55 CET — Claude: «Безопасность» и журнал отладки

- Настройки → Безопасность: защита вкл/выкл, способ входа (телефон / свой
  PIN-код с PBKDF2 и паузами), «Разрешить скриншоты» (канал
  `com.example.keyring/native`, `setSecureScreen`).
- Настройки → Для разработчика → Журнал отладки (`DebugLog`, в памяти).
- Зависимость `pointycastle` (MIT; уже была транзитивной через `encrypt`) —
  PBKDF2 для PIN-кода.
- Тесты: pin_hasher, security_settings, security_settings_page, debug_log,
  новые случаи в app_lock_gate. Версия 1.1.0+4.

## 2026-12-13 00:40 CET — Claude: окно первого запуска

- `OnboardingPage`: описание, язык (ru/en), тема (по умолчанию тёмная);
  показывается до блокировки, выбор применяется сразу. `AppPrefs` — ключи
  настроек. Тема по умолчанию во всём приложении — тёмная. Версия 1.1.0+3.
- Тесты: `test/onboarding_test.dart`.

## 2026-12-13 00:27 CET — Claude: ветка beta

- По просьбе владельца создана ветка `beta` (от `main`); PR идут в неё,
  `beta` → `main` — по команде владельца. PR #2 перенаправлен в `beta`.
- CI публикует пре-релиз `dev` и из `beta`.

## 2026-12-13 00:15 CET — Claude: тестовая версия рядом с основной

- `KEYRING_TEST_BUILD=true` даёт отдельное приложение `com.example.keyring.test`
  «keyring (тест)»; CI собирает его вторым и публикует `keyring-test.apk` в `dev`.

## 2026-12-13 00:01 CET — Claude: CI и версии Android-сборки

- CI: кэш Gradle и зеркало Maven Central от Google (init-скрипт) — Maven Central
  отвечал раннерам GitHub 429 Too Many Requests.
- Gradle 8.12 → 9.5.0, AGP 8.9.1 → 9.3.1, Kotlin 2.1.0 → 2.4.20, Java 11 → 17:
  Flutter 3.50 требует Gradle ≥ 9.3.1. Версии — как в Purpose.

## 2026-12-12 22:19 CET — Claude: безопасность хранения, блокировка, лицензия (v1.1.0)

- Ключ шифрования перенесён в `flutter_secure_storage` с автоматической
  миграцией из `SharedPreferences`; новый ключ не создаётся при существующих
  записях.
- `DatabaseHelper.init` больше не удаляет данные при ошибке открытия;
  добавлены `StorageOpenException` и `StorageGate`.
- Блокировка приложения (`local_auth`, `AppLockGate`), `FLAG_SECURE`, выключен
  бэкап Android.
- Лицензия GPL-3.0 + условие 7(b) (`LICENSE`, `NOTICE.md`), автор в «О
  приложении».
- Локализация новых строк через gen-l10n (ru, en); переход на `material_ui`.
- Исправлен падавший `widget_test.dart`; `test_all.sh` запускает все тесты.
- Добавлены CI, `.ai/`, `CLAUDE.md`, `CHANGELOG.md`; правила владельца записаны
  в `.ai/CONTEXT.md`.
- Зависимости: `flutter_secure_storage` (BSD-3), `local_auth` (BSD-3),
  `material_ui` (BSD-3), `intl` (BSD-3) — все совместимы с GPL-3.0.
  `flutter_secure_storage` 11.x не ставится из-за `package_info_plus` 8.x (win32).
