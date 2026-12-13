import 'package:encrypt/encrypt.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keyring/services/encryption_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const storage = FlutterSecureStorage();

  group('EncryptionService', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
    });

    test('encryptPassword uses v2 format and decrypts back', () async {
      final service = EncryptionService();
      await service.initialize();

      final encrypted = service.encryptPassword('super-secret');

      expect(encrypted.startsWith('v2:'), isTrue);
      expect(service.decryptPassword(encrypted), equals('super-secret'));
    });

    test('decryptPassword supports legacy payload format', () async {
      final key = Key.fromSecureRandom(32);
      final legacyIv = IV.fromSecureRandom(16);

      final encrypter = Encrypter(AES(key));
      final legacyCipher = encrypter.encrypt('legacy-password', iv: legacyIv).base64;

      SharedPreferences.setMockInitialValues({
        'encryption_key': key.base64,
        'encryption_key_iv': legacyIv.base64,
      });

      final service = EncryptionService();
      await service.initialize(hasEncryptedData: true);

      final decrypted = service.decryptPassword(legacyCipher);
      expect(decrypted, equals('legacy-password'));
    });
  });

  group('Хранение ключа', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
    });

    test('новый ключ пишется в защищённое хранилище, а не в SharedPreferences',
        () async {
      await EncryptionService().initialize();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('encryption_key'), isNull);
      expect(await storage.read(key: 'encryption_key'), isNotNull);
    });

    test('старый ключ переносится из SharedPreferences и стирается там',
        () async {
      final key = Key.fromSecureRandom(32);
      SharedPreferences.setMockInitialValues({'encryption_key': key.base64});

      final service = EncryptionService();
      await service.initialize(hasEncryptedData: true);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('encryption_key'), isNull);
      expect(await storage.read(key: 'encryption_key'), equals(key.base64));

      // Записи, зашифрованные старым ключом, по-прежнему читаются.
      final encrypter = Encrypter(AES(key));
      final iv = IV.fromSecureRandom(16);
      final cipher = 'v2:${iv.base64}:${encrypter.encrypt('pass', iv: iv).base64}';
      expect(service.decryptPassword(cipher), equals('pass'));
    });

    test('ключ из защищённого хранилища используется повторно', () async {
      final service = EncryptionService();
      await service.initialize();
      final cipher = service.encryptPassword('again');

      await service.initialize(hasEncryptedData: true);
      expect(service.decryptPassword(cipher), equals('again'));
    });

    test('остаток прерванного переноса стирается, если совпадает с ключом',
        () async {
      final key = Key.fromSecureRandom(32).base64;
      SharedPreferences.setMockInitialValues({'encryption_key': key});
      FlutterSecureStorage.setMockInitialValues({'encryption_key': key});

      await EncryptionService().initialize(hasEncryptedData: true);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('encryption_key'), isNull);
    });

    test('чужая копия ключа в SharedPreferences не удаляется', () async {
      final other = Key.fromSecureRandom(32).base64;
      SharedPreferences.setMockInitialValues({'encryption_key': other});
      FlutterSecureStorage.setMockInitialValues(
        {'encryption_key': Key.fromSecureRandom(32).base64},
      );

      await EncryptionService().initialize(hasEncryptedData: true);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('encryption_key'), equals(other));
    });

    test('нет ключа, но есть записи — ошибка, новый ключ не создаётся',
        () async {
      final service = EncryptionService();

      await expectLater(
        service.initialize(hasEncryptedData: true),
        throwsA(isA<EncryptionKeyMissingException>()),
      );
      expect(service.isInitialized, isFalse);
      expect(await storage.read(key: 'encryption_key'), isNull);
    });
  });
}
