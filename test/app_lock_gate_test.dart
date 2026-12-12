import 'package:flutter_test/flutter_test.dart';
import 'package:keyring/services/device_authenticator.dart';
import 'package:keyring/widgets/app_lock_gate.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

void main() {
  Widget gate(FakeAuthenticator auth, {DateTime Function()? clock}) {
    return testApp(
      builder: (context, child) => AppLockGate(
        authenticator: auth,
        clock: clock ?? DateTime.now,
        child: child,
      ),
    );
  }

  testWidgets('успешная проверка открывает приложение', (tester) async {
    final auth = FakeAuthenticator([AuthOutcome.success]);
    await tester.pumpWidget(gate(auth));
    await tester.pumpAndSettle();

    expect(auth.calls, 1);
    expect(auth.reasons.single, contains('Ключницу'));
    expect(find.text('СЕКРЕТ'), findsOneWidget);
    expect(find.text('Ключница заблокирована'), findsNothing);
  });

  testWidgets('неудача оставляет замок; повтор открывает', (tester) async {
    final auth = FakeAuthenticator([AuthOutcome.failed, AuthOutcome.success]);
    await tester.pumpWidget(gate(auth));
    await tester.pumpAndSettle();

    expect(find.text('Ключница заблокирована'), findsOneWidget);
    expect(find.textContaining('Не удалось подтвердить'), findsOneWidget);
    // Содержимое не рисуется.
    expect(find.text('СЕКРЕТ'), findsNothing);

    await tester.tap(find.text('Разблокировать'));
    await tester.pumpAndSettle();

    expect(auth.calls, 2);
    expect(find.text('СЕКРЕТ'), findsOneWidget);
  });

  testWidgets('без блокировки экрана — предупреждение, затем вход',
      (tester) async {
    final auth = FakeAuthenticator([AuthOutcome.notAvailable]);
    await tester.pumpWidget(gate(auth));
    await tester.pumpAndSettle();

    expect(find.text('Телефон не защищён'), findsOneWidget);
    expect(find.text('СЕКРЕТ'), findsNothing);

    await tester.tap(find.text('Продолжить без защиты'));
    await tester.pumpAndSettle();
    expect(find.text('СЕКРЕТ'), findsOneWidget);
  });

  testWidgets('до первой разблокировки содержимое не строится', (tester) async {
    var built = 0;
    await tester.pumpWidget(testApp(
      builder: (context, child) => AppLockGate(
        authenticator: FakeAuthenticator([AuthOutcome.failed]),
        child: child,
      ),
      home: Builder(builder: (context) {
        built++;
        return const Text('СЕКРЕТ');
      }),
    ));
    await tester.pumpAndSettle();

    expect(built, 0);
  });

  group('повторная блокировка', () {
    late DateTime now;

    Future<void> background(WidgetTester tester, Duration away) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      now = now.add(away);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
    }

    setUp(() => now = DateTime(2026, 12, 12, 12));

    testWidgets('после 30 с в фоне приложение снова заперто', (tester) async {
      final auth = FakeAuthenticator([AuthOutcome.success, AuthOutcome.failed]);
      await tester.pumpWidget(gate(auth, clock: () => now));
      await tester.pumpAndSettle();
      expect(find.text('СЕКРЕТ'), findsOneWidget);

      await background(tester, const Duration(seconds: 31));

      expect(auth.calls, 2);
      expect(find.text('Ключница заблокирована'), findsOneWidget);
      expect(find.text('СЕКРЕТ'), findsNothing);
    });

    testWidgets('короткий уход не запирает', (tester) async {
      final auth = FakeAuthenticator([AuthOutcome.success]);
      await tester.pumpWidget(gate(auth, clock: () => now));
      await tester.pumpAndSettle();

      await background(tester, const Duration(seconds: 10));

      expect(auth.calls, 1);
      expect(find.text('СЕКРЕТ'), findsOneWidget);
    });
  });
}
