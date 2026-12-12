# Ключница — памятка для Claude

**Сначала прочитай `.ai/CONTEXT.md`** — правила владельца (обращение, ветки,
строка в коммитах, тесты, локализация, документы), журнал
`.ai/CHANGELOG_AI.md` и устройство проекта `.ai/ARCHITECTURE.md`.

## Команды

```bash
flutter pub get
flutter analyze     # без замечаний
flutter test        # все тесты зелёные
```

APK собирает CI (`.github/workflows/ci.yml`), артефакт `keyring-apk` и
пре-релиз `dev`.

## MethodChannel `com.example.keyring/native`

Kotlin: `MainActivity.kt`. Dart: `lib/native/native_channel.dart`.

| Метод | Аргументы | Ответ |
|---|---|---|
| `setSecureScreen` | `{secure: bool}` | `null` — включает/выключает `FLAG_SECURE` |

Новый метод — сразу добавить в эту таблицу.
