import 'package:flutter_test/flutter_test.dart';
import 'package:keyring/services/database_helper.dart';
import 'package:keyring/services/encryption_service.dart';
import 'package:keyring/widgets/storage_gate.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

void main() {
  Widget gate(Future<void> Function() open) {
    return testApp(
      builder: (context, child) => child,
      home: StorageGate(
        open: open,
        builder: (context) => const Scaffold(body: Text('ЗАПИСИ')),
      ),
    );
  }

  testWidgets('хранилище открылось — показываем записи', (tester) async {
    await tester.pumpWidget(gate(() async {}));
    await tester.pumpAndSettle();
    expect(find.text('ЗАПИСИ'), findsOneWidget);
  });

  testWidgets('ошибка открытия — экран с «Повторить», повтор помогает',
      (tester) async {
    var attempts = 0;
    await tester.pumpWidget(gate(() async {
      attempts++;
      if (attempts == 1) throw StorageOpenException('busy');
    }));
    await tester.pumpAndSettle();

    expect(find.text('Не удалось открыть хранилище'), findsOneWidget);
    expect(find.textContaining('не изменены и не удалены'), findsOneWidget);
    expect(find.text('ЗАПИСИ'), findsNothing);

    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(find.text('ЗАПИСИ'), findsOneWidget);
  });

  testWidgets('нет ключа — отдельное объяснение', (tester) async {
    await tester.pumpWidget(
      gate(() async => throw EncryptionKeyMissingException()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ключ шифрования недоступен'), findsOneWidget);
  });
}
