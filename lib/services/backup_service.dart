import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

import '../models/credential.dart';
import '../models/folder.dart';
import 'database_helper.dart';
import 'debug_log.dart';

/// Файл не является резервной копией Ключницы или повреждён.
class BackupFormatException implements Exception {
  BackupFormatException(this.reason);
  final String reason;
  @override
  String toString() => 'BackupFormatException: $reason';
}

/// Неверный пароль резервной копии (или файл изменён).
class BackupWrongPasswordException implements Exception {
  @override
  String toString() => 'BackupWrongPasswordException';
}

/// Содержимое резервной копии.
class BackupData {
  BackupData({required this.folders, required this.credentials});

  final List<Folder> folders;

  /// Пароли — открытым текстом: копия шифруется целиком.
  final List<Credential> credentials;

  Map<String, dynamic> toJson() => {
    'folders': folders.map((f) => f.toJson()).toList(),
    'credentials': credentials.map((c) => c.toJson()).toList(),
  };

  factory BackupData.fromJson(Map<String, dynamic> json) => BackupData(
    folders: (json['folders'] as List? ?? const [])
        .map((f) => Folder.fromJson(Map<String, dynamic>.from(f as Map)))
        .toList(),
    credentials: (json['credentials'] as List? ?? const [])
        .map((c) => Credential.fromJson(Map<String, dynamic>.from(c as Map)))
        .toList(),
  );
}

/// Итог импорта.
class ImportResult {
  const ImportResult({
    required this.credentialsAdded,
    required this.foldersAdded,
    required this.duplicatesSkipped,
  });

  final int credentialsAdded;
  final int foldersAdded;
  final int duplicatesSkipped;
}

/// Итог сбора данных для экспорта.
class ExportSnapshot {
  const ExportSnapshot(this.data, {required this.unreadable});

  final BackupData data;

  /// Записи, которые не удалось расшифровать: в копию они не попали.
  final int unreadable;
}

/// Зашифрованная резервная копия: экспорт и импорт через файл.
///
/// Файл — JSON:
/// ```
/// {"format":"keyring-backup","version":1,
///  "kdf":{"name":"pbkdf2-sha256","iterations":N,"salt":"…"},
///  "cipher":{"name":"aes-256-gcm","nonce":"…"},
///  "data":"…"}
/// ```
/// `data` — зашифрованный [BackupData] в JSON. Ключ выводится из пароля
/// копии (PBKDF2-HMAC-SHA256); GCM проверяет и пароль, и целостность.
class BackupService {
  const BackupService({this.iterations = defaultIterations});

  static const int defaultIterations = 300000;
  static const String format = 'keyring-backup';
  static const int version = 1;
  static const String fileExtension = 'keyring';
  static const int minPasswordLength = 8;

  /// Связывает шифртекст с форматом: подмена заголовка ломает проверку GCM.
  static final Uint8List _aad = Uint8List.fromList(
    utf8.encode('$format-v$version'),
  );

  final int iterations;

  /// Имя файла: `keyring-2026-12-13.keyring`.
  static String fileName(DateTime now) {
    String two(int v) => v.toString().padLeft(2, '0');
    return 'keyring-${now.year}-${two(now.month)}-${two(now.day)}.$fileExtension';
  }

  // ---------- Шифрование ----------

  Future<Uint8List> encrypt(BackupData data, String password) async {
    final random = Random.secure();
    Uint8List randomBytes(int n) =>
        Uint8List.fromList(List.generate(n, (_) => random.nextInt(256)));
    final salt = randomBytes(16);
    final nonce = randomBytes(12);
    final key = await _deriveKey(password, salt, iterations);
    final plain = Uint8List.fromList(utf8.encode(jsonEncode(data.toJson())));
    final cipher = _gcm(true, key, nonce).process(plain);
    final file = {
      'format': format,
      'version': version,
      'kdf': {
        'name': 'pbkdf2-sha256',
        'iterations': iterations,
        'salt': base64.encode(salt),
      },
      'cipher': {'name': 'aes-256-gcm', 'nonce': base64.encode(nonce)},
      'data': base64.encode(cipher),
    };
    return Uint8List.fromList(utf8.encode(jsonEncode(file)));
  }

  Future<BackupData> decrypt(Uint8List bytes, String password) async {
    final Map<String, dynamic> file;
    final Uint8List salt, nonce, cipher;
    final int rounds;
    try {
      file = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      if (file['format'] != format) {
        throw BackupFormatException('not a keyring backup');
      }
      if (file['version'] != version) {
        throw BackupFormatException('unsupported version ${file['version']}');
      }
      final kdf = file['kdf'] as Map<String, dynamic>;
      final c = file['cipher'] as Map<String, dynamic>;
      if (kdf['name'] != 'pbkdf2-sha256' || c['name'] != 'aes-256-gcm') {
        throw BackupFormatException('unsupported algorithm');
      }
      rounds = kdf['iterations'] as int;
      salt = base64.decode(kdf['salt'] as String);
      nonce = base64.decode(c['nonce'] as String);
      cipher = base64.decode(file['data'] as String);
      if (rounds <= 0 || rounds > 10000000) {
        throw BackupFormatException('bad iterations');
      }
    } on BackupFormatException {
      rethrow;
    } catch (_) {
      throw BackupFormatException('unreadable file');
    }

    final key = await _deriveKey(password, salt, rounds);
    final Uint8List plain;
    try {
      plain = _gcm(false, key, nonce).process(cipher);
    } on InvalidCipherTextException {
      throw BackupWrongPasswordException();
    } on ArgumentError {
      throw BackupWrongPasswordException();
    }
    try {
      return BackupData.fromJson(
        jsonDecode(utf8.decode(plain)) as Map<String, dynamic>,
      );
    } catch (_) {
      throw BackupFormatException('bad content');
    }
  }

  static GCMBlockCipher _gcm(
    bool forEncryption,
    Uint8List key,
    Uint8List nonce,
  ) {
    return GCMBlockCipher(
      AESEngine(),
    )..init(forEncryption, AEADParameters(KeyParameter(key), 128, nonce, _aad));
  }

  static Future<Uint8List> _deriveKey(
    String password,
    Uint8List salt,
    int rounds,
  ) {
    Uint8List derive() {
      final kdf = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
        ..init(Pbkdf2Parameters(salt, rounds, 32));
      return kdf.process(Uint8List.fromList(utf8.encode(password)));
    }

    // Рабочее число итераций — в отдельном изоляте, чтобы не подвешивать UI.
    if (rounds < 10000) return Future.value(derive());
    return Isolate.run(derive);
  }

  // ---------- Данные ----------

  /// Все папки и записи (пароли расшифрованы) для экспорта.
  Future<ExportSnapshot> collect(DatabaseHelper db) async {
    await db.init();
    final folders = await db.getAllFolders();
    final credentials = await db.getAllCredentials();
    final unreadable = db.storedCredentialCount - credentials.length;
    DebugLog.instance.add(
      'Экспорт: записей ${credentials.length}, папок ${folders.length}'
      '${unreadable > 0 ? ', не расшифровано $unreadable' : ''}',
    );
    return ExportSnapshot(
      BackupData(folders: folders, credentials: credentials),
      unreadable: unreadable < 0 ? 0 : unreadable,
    );
  }

  /// Добавляет записи из копии к существующим. Ничего не удаляет и не
  /// перезаписывает. Папки с тем же названием объединяются, точные дубликаты
  /// записей (название, логин, пароль, адрес и папка) пропускаются.
  Future<ImportResult> restore(DatabaseHelper db, BackupData data) async {
    await db.init();
    final existingFolders = await db.getAllFolders();
    final folderIdByName = {
      for (final f in existingFolders) f.name.trim().toLowerCase(): f.id!,
    };

    // id папки в копии → id папки здесь.
    final folderIdMap = <int, int>{};
    var foldersAdded = 0;
    for (final folder in data.folders) {
      final name = folder.name.trim().toLowerCase();
      var id = folderIdByName[name];
      if (id == null) {
        id = await db.insertFolder(
          Folder(
            name: folder.name,
            color: folder.color,
            createdAt: folder.createdAt,
            updatedAt: folder.updatedAt,
          ),
        );
        folderIdByName[name] = id;
        foldersAdded++;
      }
      if (folder.id != null) folderIdMap[folder.id!] = id;
    }

    String fingerprint(Credential c, int? folderId) =>
        jsonEncode([c.title, c.username, c.password, c.url ?? '', folderId]);
    final existing = {
      for (final c in await db.getAllCredentials()) fingerprint(c, c.folderId),
    };

    var added = 0;
    var skipped = 0;
    for (final c in data.credentials) {
      final folderId = c.folderId == null ? null : folderIdMap[c.folderId];
      final key = fingerprint(c, folderId);
      if (existing.contains(key)) {
        skipped++;
        continue;
      }
      await db.insertCredential(
        Credential(
          title: c.title,
          username: c.username,
          password: c.password,
          url: c.url,
          notes: c.notes,
          folderId: folderId,
          customFields: Map.of(c.customFields),
          customFieldTypes: Map.of(c.customFieldTypes),
          createdAt: c.createdAt,
          updatedAt: c.updatedAt,
        ),
      );
      existing.add(key);
      added++;
    }

    DebugLog.instance.add(
      'Импорт: добавлено записей $added, папок $foldersAdded, '
      'пропущено дубликатов $skipped',
    );
    return ImportResult(
      credentialsAdded: added,
      foldersAdded: foldersAdded,
      duplicatesSkipped: skipped,
    );
  }
}
