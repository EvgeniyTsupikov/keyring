import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Работа с файлами резервной копии на устройстве; в тестах подменяется.
abstract class BackupFiles {
  /// Системное окно «Сохранить как». `false` — пользователь отменил.
  Future<bool> save(String fileName, Uint8List bytes);

  /// Системное меню «Отправить» (почта, мессенджер, облако).
  Future<void> share(String fileName, Uint8List bytes, {String? subject});

  /// Выбор файла для импорта. `null` — пользователь отменил.
  Future<Uint8List?> pick();
}

class PlatformBackupFiles implements BackupFiles {
  const PlatformBackupFiles();

  @override
  Future<bool> save(String fileName, Uint8List bytes) async {
    final path = await FilePicker.saveFile(fileName: fileName, bytes: bytes);
    return path != null;
  }

  @override
  Future<void> share(
    String fileName,
    Uint8List bytes, {
    String? subject,
  }) async {
    final dir = Directory(
      '${(await getTemporaryDirectory()).path}/backup-share',
    );
    // Копии от прошлых отправок больше не нужны (они зашифрованы, но всё же).
    if (await dir.exists()) await dir.delete(recursive: true);
    await dir.create(recursive: true);
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/octet-stream')],
        subject: subject,
      ),
    );
  }

  @override
  Future<Uint8List?> pick() async {
    // Фильтр по расширению .keyring на Android ненадёжен — показываем все файлы,
    // формат проверяется при чтении.
    final files = await FilePicker.pickFiles();
    if (files.isEmpty) return null;
    final file = files.first;
    // Слишком большой файл не читаем в память целиком.
    final length = file.lengthSync() ?? await file.length();
    if (length != null && length > maxBackupBytes) {
      throw const BackupFileTooLargeException();
    }
    return file.readAsBytes();
  }
}

/// Предельный размер файла копии при импорте.
/// Выбранный файл больше [maxBackupBytes].
class BackupFileTooLargeException implements Exception {
  const BackupFileTooLargeException();
}

const int maxBackupBytes = 50 * 1024 * 1024;
