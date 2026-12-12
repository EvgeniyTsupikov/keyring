# Журнал работы AI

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
