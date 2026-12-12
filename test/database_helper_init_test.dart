import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:keyring/services/database_helper.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('keyring_init_');
    Hive.init(dir.path);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('ошибка открытия не удаляет сохранённые записи', () async {
    // Записи на диске.
    final box = await Hive.openBox('credentials');
    await box.put('1', {'title': 'Почта'});
    await box.close();
    final credentialsFile = File('${dir.path}/credentials.hive');
    final sizeBefore = await credentialsFile.length();

    // Папки открыть невозможно: на месте файла каталог.
    await Directory('${dir.path}/folders.hive').create();

    // Hive дублирует ошибку открытия ещё и в необработанный Future, поэтому
    // ловим её в отдельной зоне — проверяем то, что получает приложение.
    final result = Completer<Object?>();
    runZonedGuarded(() async {
      try {
        await DatabaseHelper().init();
        result.complete(null);
      } catch (e) {
        result.complete(e);
      }
    }, (error, stack) {
      if (error is! FileSystemException) throw error;
    });
    expect(await result.future, isA<StorageOpenException>());

    expect(await credentialsFile.exists(), isTrue);
    expect(await credentialsFile.length(), equals(sizeBefore));
  });

  test('hasCredentials отражает наличие записей', () async {
    final box = await Hive.openBox('credentials');
    await box.put('1', {'title': 'Почта'});

    final db = DatabaseHelper();
    await db.init();
    expect(db.hasCredentials, isTrue);

    await box.clear();
    expect(db.hasCredentials, isFalse);
  });
}
