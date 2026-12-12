import 'package:encrypt/encrypt.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'debug_log.dart';

/// Ключа шифрования нет, а зашифрованные записи есть.
///
/// Новый ключ в этом случае не создаётся: иначе старые записи стали бы
/// нечитаемыми навсегда.
class EncryptionKeyMissingException implements Exception {
  @override
  String toString() => 'EncryptionKeyMissingException';
}

/// Шифрование паролей ключом AES-256.
///
/// Ключ хранится в защищённом хранилище платформы (на Android — под защитой
/// Android Keystore). До версии 1.1.0 ключ лежал открытым текстом в
/// `SharedPreferences`; [initialize] переносит его оттуда и стирает старую копию.
class EncryptionService {
  static final EncryptionService _instance = EncryptionService._internal();
  factory EncryptionService() => _instance;
  EncryptionService._internal();

  static const String _keyStorageKey = 'encryption_key';
  static const String _ivStorageKey = 'encryption_key_iv';
  static const String _cipherV2Prefix = 'v2:';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Key? _key;
  IV? _legacyIv;

  /// Загружает ключ шифрования.
  ///
  /// [hasEncryptedData] — есть ли уже сохранённые записи. Если ключа нет нигде,
  /// а записи есть, бросает [EncryptionKeyMissingException] вместо того,
  /// чтобы создать новый ключ. Ошибки чтения защищённого хранилища
  /// пробрасываются как есть — по той же причине.
  Future<void> initialize({bool hasEncryptedData = false}) async {
    _key = null;
    _legacyIv = null;

    final prefs = await SharedPreferences.getInstance();
    final secureKey = await _secureStorage.read(key: _keyStorageKey);
    final legacyKey = prefs.getString(_keyStorageKey);

    final String keyBase64;
    if (secureKey != null) {
      keyBase64 = secureKey;
      // Открытая копия осталась после прерванного переноса — стираем.
      // Если копия другая, не трогаем её: удалять чужой ключ автоматически
      // нельзя, это может быть последняя копия.
      if (legacyKey == secureKey) {
        await prefs.remove(_keyStorageKey);
      }
    } else if (legacyKey != null) {
      // Перенос ключа из SharedPreferences: сначала записываем и проверяем
      // новую копию, только потом стираем старую.
      await _secureStorage.write(key: _keyStorageKey, value: legacyKey);
      final stored = await _secureStorage.read(key: _keyStorageKey);
      if (stored != legacyKey) {
        throw StateError('Encryption key migration failed');
      }
      await prefs.remove(_keyStorageKey);
      keyBase64 = legacyKey;
      DebugLog.instance.add('Ключ шифрования перенесён в защищённое хранилище');
    } else {
      if (hasEncryptedData) {
        DebugLog.instance.add('Ключа шифрования нет, а записи есть');
        throw EncryptionKeyMissingException();
      }
      keyBase64 = Key.fromSecureRandom(32).base64;
      await _secureStorage.write(key: _keyStorageKey, value: keyBase64);
      DebugLog.instance.add('Создан новый ключ шифрования');
    }

    _key = Key.fromBase64(keyBase64);

    // Общий IV нужен только для расшифровки записей старого формата (без
    // префикса v2:). IV не секретен; новые записи используют случайный IV.
    final storedIv = prefs.getString(_ivStorageKey);
    if (storedIv != null) {
      _legacyIv = IV.fromBase64(storedIv);
    }
  }

  /// Шифрование пароля
  String encryptPassword(String password) {
    if (_key == null) {
      throw Exception('EncryptionService not initialized');
    }

    final iv = IV.fromSecureRandom(16);
    final encrypter = Encrypter(AES(_key!));
    final encrypted = encrypter.encrypt(password, iv: iv);
    return '$_cipherV2Prefix${iv.base64}:${encrypted.base64}';
  }

  /// Расшифровка пароля
  String decryptPassword(String encryptedPassword) {
    if (_key == null) {
      throw Exception('EncryptionService not initialized');
    }

    final encrypter = Encrypter(AES(_key!));

    if (encryptedPassword.startsWith(_cipherV2Prefix)) {
      final payload = encryptedPassword.substring(_cipherV2Prefix.length);
      final separatorIndex = payload.indexOf(':');
      if (separatorIndex <= 0 || separatorIndex >= payload.length - 1) {
        throw Exception('Invalid encrypted payload format');
      }

      final ivBase64 = payload.substring(0, separatorIndex);
      final cipherBase64 = payload.substring(separatorIndex + 1);
      final iv = IV.fromBase64(ivBase64);
      final encrypted = Encrypted.fromBase64(cipherBase64);
      return encrypter.decrypt(encrypted, iv: iv);
    }

    if (_legacyIv == null) {
      throw Exception('Legacy IV not found for backward compatibility decrypt');
    }

    final encrypted = Encrypted.fromBase64(encryptedPassword);
    return encrypter.decrypt(encrypted, iv: _legacyIv!);
  }

  /// Проверка инициализации
  bool get isInitialized => _key != null;
}
