import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:keyring/models/credential.dart';
import 'package:keyring/models/folder.dart';
import 'package:keyring/services/backup_service.dart';
import 'package:keyring/services/database_helper.dart';
import 'package:keyring/services/encryption_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const service = BackupService(iterations: 1000);
  final date = DateTime(2026, 12, 13);

  BackupData sample() => BackupData(
    folders: [
      Folder(
        id: 7,
        name: 'Работа',
        color: '#ff0000',
        createdAt: date,
        updatedAt: date,
      ),
    ],
    credentials: [
      Credential(
        id: 1,
        title: 'Почта',
        username: 'me',
        password: 'p@ss-секрет',
        url: 'https://mail.example',
        folderId: 7,
        customFields: {'PIN': '1234'},
        customFieldTypes: {'PIN': 'password'},
        createdAt: date,
        updatedAt: date,
      ),
    ],
  );

  group('шифрование файла', () {
    test('экспорт и импорт тем же паролем возвращают те же данные', () async {
      final bytes = await service.encrypt(sample(), 'correct horse');
      final data = await service.decrypt(bytes, 'correct horse');

      expect(data.folders.single.name, 'Работа');
      final c = data.credentials.single;
      expect(c.password, 'p@ss-секрет');
      expect(c.customFields['PIN'], '1234');
      expect(c.folderId, 7);
    });

    test('в файле нет открытых паролей и названий', () async {
      final text = utf8.decode(
        await service.encrypt(sample(), 'correct horse'),
      );
      expect(text, isNot(contains('p@ss')));
      expect(text, isNot(contains('Почта')));
      expect(jsonDecode(text)['format'], 'keyring-backup');
    });

    test('неверный пароль — понятная ошибка', () async {
      final bytes = await service.encrypt(sample(), 'correct horse');
      await expectLater(
        service.decrypt(bytes, 'wrong horse'),
        throwsA(isA<BackupWrongPasswordException>()),
      );
    });

    test('изменённый файл не принимается', () async {
      final bytes = await service.encrypt(sample(), 'correct horse');
      final json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      final data = base64.decode(json['data'] as String);
      data[0] ^= 1;
      json['data'] = base64.encode(data);
      await expectLater(
        service.decrypt(
          Uint8List.fromList(utf8.encode(jsonEncode(json))),
          'correct horse',
        ),
        throwsA(isA<BackupWrongPasswordException>()),
      );
    });

    test('чужой файл — ошибка формата', () async {
      await expectLater(
        service.decrypt(Uint8List.fromList(utf8.encode('привет')), 'x'),
        throwsA(isA<BackupFormatException>()),
      );
      await expectLater(
        service.decrypt(
          Uint8List.fromList(utf8.encode('{"format":"other"}')),
          'x',
        ),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('имя файла', () {
      expect(
        BackupService.fileName(DateTime(2026, 3, 5)),
        'keyring-2026-03-05.keyring',
      );
    });
  });

  group('сбор и восстановление', () {
    late Directory dir;
    final db = DatabaseHelper();

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      dir = await Directory.systemTemp.createTemp('keyring_backup_');
      Hive.init(dir.path);
      await db.init();
      await EncryptionService().initialize();
    });

    tearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });

    test('экспорт → импорт в пустое хранилище восстанавливает всё', () async {
      final folderId = await db.insertFolder(
        Folder(name: 'Работа', createdAt: date, updatedAt: date),
      );
      await db.insertCredential(
        Credential(
          title: 'Почта',
          username: 'me',
          password: 'secret',
          folderId: folderId,
          createdAt: date,
          updatedAt: date,
        ),
      );
      await db.insertCredential(
        Credential(
          title: 'Банк',
          username: 'me',
          password: 'secret2',
          createdAt: date,
          updatedAt: date,
        ),
      );

      final snapshot = await service.collect(db);
      expect(snapshot.unreadable, 0);
      final bytes = await service.encrypt(snapshot.data, 'password1');

      // Очищаем хранилище и восстанавливаем.
      for (final c in await db.getAllCredentials()) {
        await db.deleteCredential(c.id!);
      }
      for (final f in await db.getAllFolders()) {
        await db.deleteFolder(f.id!);
      }

      final result = await service.restore(
        db,
        await service.decrypt(bytes, 'password1'),
      );
      expect(result.credentialsAdded, 2);
      expect(result.foldersAdded, 1);

      final restored = await db.getAllCredentials();
      final mail = restored.firstWhere((c) => c.title == 'Почта');
      expect(mail.password, 'secret');
      final folders = await db.getAllFolders();
      expect(mail.folderId, folders.single.id);
    });

    test(
      'повторный импорт ничего не дублирует, папки объединяются по названию',
      () async {
        await db.insertFolder(
          Folder(name: 'работа ', createdAt: date, updatedAt: date),
        );
        final data = sample();

        final first = await service.restore(db, data);
        expect(first.credentialsAdded, 1);
        expect(first.foldersAdded, 0);

        final second = await service.restore(db, data);
        expect(second.credentialsAdded, 0);
        expect(second.duplicatesSkipped, 1);
        expect((await db.getAllCredentials()).length, 1);
        expect((await db.getAllFolders()).length, 1);
      },
    );
  });
}
