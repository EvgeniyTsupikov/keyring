import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keyring/models/credential.dart';
import 'package:keyring/pages/backup_page.dart';
import 'package:keyring/services/backup_files.dart';
import 'package:keyring/services/backup_service.dart';
import 'package:keyring/services/device_authenticator.dart';
import 'package:keyring/services/security_settings.dart';
import 'package:keyring/widgets/security_scope.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';

class FakeFiles implements BackupFiles {
  Uint8List? saved;
  String? savedName;
  Uint8List? shared;
  Uint8List? toPick;
  Object? pickError;

  @override
  Future<bool> save(String fileName, Uint8List bytes) async {
    savedName = fileName;
    saved = bytes;
    return true;
  }

  @override
  Future<void> share(
    String fileName,
    Uint8List bytes, {
    String? subject,
  }) async {
    shared = bytes;
  }

  @override
  Future<Uint8List?> pick() async {
    if (pickError != null) throw pickError!;
    return toPick;
  }
}

void main() {
  const service = BackupService(iterations: 1000);
  final date = DateTime(2026, 12, 13);
  final data = BackupData(
    folders: const [],
    credentials: [
      Credential(
        title: 'Почта',
        username: 'me',
        password: 'secret',
        createdAt: date,
        updatedAt: date,
      ),
    ],
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  Future<FakeAuthenticator> open(
    WidgetTester tester,
    FakeFiles files, {
    List<AuthOutcome> auth = const [AuthOutcome.success],
    Future<ImportResult> Function(BackupData)? restore,
  }) async {
    final authenticator = FakeAuthenticator(auth);
    await tester.pumpWidget(
      testApp(
        builder: (context, child) => SecurityScope(
          settings: SecuritySettings(authenticator: authenticator),
          child: child,
        ),
        home: BackupPage(
          files: files,
          service: service,
          collect: () async => ExportSnapshot(data, unreadable: 0),
          restore: restore,
          clock: () => date,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return authenticator;
  }

  Future<void> enterExportPassword(
    WidgetTester tester,
    String a,
    String b,
  ) async {
    await tester.enterText(find.widgetWithText(TextFormField, 'Пароль'), a);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Повторите пароль'),
      b,
    );
    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
  }

  testWidgets('экспорт: подтверждение, пароль, сохранение на устройстве', (
    tester,
  ) async {
    final files = FakeFiles();
    final auth = await open(tester, files);

    await tester.tap(find.text('Экспорт'));
    await tester.pumpAndSettle();
    expect(auth.calls, 1);

    // Короткий пароль и несовпадение не проходят.
    await enterExportPassword(tester, 'short', 'short');
    expect(find.text('Не короче 8 символов'), findsOneWidget);
    await enterExportPassword(tester, 'long enough', 'long enougH');
    expect(find.text('Пароли не совпадают'), findsOneWidget);
    await enterExportPassword(tester, 'long enough', 'long enough');

    await tester.tap(find.text('Сохранить на устройстве'));
    await tester.pumpAndSettle();

    expect(files.savedName, 'keyring-2026-12-13.keyring');
    final back = await service.decrypt(files.saved!, 'long enough');
    expect(back.credentials.single.password, 'secret');
    expect(find.text('Копия сохранена'), findsOneWidget);
  });

  testWidgets('экспорт: «Отправить»', (tester) async {
    final files = FakeFiles();
    await open(tester, files);
    await tester.tap(find.text('Экспорт'));
    await tester.pumpAndSettle();
    await enterExportPassword(tester, 'long enough', 'long enough');
    await tester.tap(find.text('Отправить'));
    await tester.pumpAndSettle();
    expect(files.shared, isNotNull);
  });

  testWidgets('экспорт без подтверждения личности не начинается', (
    tester,
  ) async {
    final files = FakeFiles();
    await open(tester, files, auth: [AuthOutcome.failed]);
    await tester.tap(find.text('Экспорт'));
    await tester.pumpAndSettle();
    expect(find.text('Пароль резервной копии'), findsNothing);
  });

  testWidgets('импорт: пароль, подтверждение, итог', (tester) async {
    final files = FakeFiles()
      ..toPick = await service.encrypt(data, 'long enough');
    BackupData? restored;
    await open(
      tester,
      files,
      restore: (d) async {
        restored = d;
        return const ImportResult(
          credentialsAdded: 1,
          foldersAdded: 0,
          duplicatesSkipped: 0,
        );
      },
    );

    await tester.tap(find.text('Импорт'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'wrong password');
    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    expect(find.text('Неверный пароль или файл повреждён'), findsOneWidget);
    expect(restored, isNull);
    // Ждём, пока уйдёт сообщение об ошибке.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Импорт'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'long enough');
    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    expect(find.textContaining('В файле записей: 1, папок: 0'), findsOneWidget);

    await tester.tap(find.text('Добавить'));
    await tester.pumpAndSettle();
    expect(restored!.credentials.single.title, 'Почта');
    expect(find.textContaining('Добавлено записей: 1'), findsOneWidget);
  });
  testWidgets('импорт: слишком большой файл не читается', (tester) async {
    final files = FakeFiles()..pickError = const BackupFileTooLargeException();
    await open(tester, files);
    await tester.tap(find.text('Импорт'));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
