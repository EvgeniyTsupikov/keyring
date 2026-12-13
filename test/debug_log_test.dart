import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keyring/pages/debug_log_page.dart';
import 'package:keyring/services/debug_log.dart';

import 'test_app.dart';

void main() {
  final log = DebugLog.instance;

  setUp(log.clear);

  test('новые записи первыми, старые вытесняются', () {
    for (var i = 0; i < DebugLog.maxEntries + 10; i++) {
      log.add('событие $i');
    }
    expect(log.entries.length, DebugLog.maxEntries);
    expect(log.entries.first.message, 'событие ${DebugLog.maxEntries + 9}');
  });

  test('ошибка: тип и обрезанный первый абзац текста', () {
    log.error('Загрузка', StateError('${'x' * 1000}\nвторая строка'));
    final e = log.entries.single;
    expect(e.isError, isTrue);
    expect(e.message, startsWith('Загрузка: StateError:'));
    expect(e.message, isNot(contains('вторая строка')));
    expect(e.message.length, lessThan(400));
  });

  testWidgets('экран журнала: записи, копирование, очистка', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );

    log.add('Хранилище открыто');
    await tester.pumpWidget(
      testApp(
        builder: (context, child) => child,
        home: const DebugLogPage(header: 'Keyring 1.1.0'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Хранилище открыто'), findsOneWidget);

    await tester.tap(find.byTooltip('Копировать'));
    await tester.pumpAndSettle();
    expect(copied, startsWith('Keyring 1.1.0\n'));
    expect(copied, contains('Хранилище открыто'));

    await tester.tap(find.byTooltip('Очистить'));
    await tester.pumpAndSettle();
    expect(find.text('Журнал пуст'), findsOneWidget);
  });
}
