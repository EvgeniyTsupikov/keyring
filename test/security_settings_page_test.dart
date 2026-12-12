import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keyring/pages/security_settings_page.dart';
import 'package:keyring/services/device_authenticator.dart';
import 'package:keyring/services/pin_hasher.dart';
import 'package:keyring/services/security_settings.dart';
import 'package:keyring/widgets/security_scope.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  SecuritySettings settings(List<AuthOutcome> outcomes) => SecuritySettings(
    authenticator: FakeAuthenticator(outcomes),
    pinHasher: const PinHasher(iterations: 1000),
  );

  Future<void> open(WidgetTester tester, SecuritySettings s) async {
    await tester.pumpWidget(
      testApp(
        builder: (context, child) => SecurityScope(settings: s, child: child),
        home: const SecuritySettingsPage(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> typePin(WidgetTester tester, String pin) async {
    for (final d in pin.split('')) {
      await tester.tap(find.text(d));
      await tester.pump();
    }
    await tester.tap(find.bySemanticsLabel('Готово'));
    await tester.pumpAndSettle();
  }

  Finder lockSwitch() => find.widgetWithText(SwitchListTile, 'Защита входа');

  testWidgets('выключить защиту нельзя без подтверждения личности', (
    tester,
  ) async {
    final s = settings([AuthOutcome.failed, AuthOutcome.success]);
    await open(tester, s);

    await tester.tap(lockSwitch());
    await tester.pumpAndSettle();
    expect(s.lockEnabled, isTrue);

    await tester.tap(lockSwitch());
    await tester.pumpAndSettle();
    expect(s.lockEnabled, isFalse);
    expect(
      find.textContaining('Без защиты пароли увидит любой'),
      findsOneWidget,
    );
  });

  testWidgets('переход на отдельный PIN-код: подтверждение, ввод, повтор', (
    tester,
  ) async {
    final s = settings([AuthOutcome.success]);
    await open(tester, s);

    await tester.tap(find.text('Отдельный PIN-код'));
    await tester.pumpAndSettle();
    expect(find.text('Придумайте PIN-код'), findsOneWidget);

    await typePin(tester, '1357');
    expect(find.text('Повторите PIN-код'), findsOneWidget);
    await typePin(tester, '1350');
    expect(
      find.text('PIN-коды не совпали. Попробуйте ещё раз.'),
      findsOneWidget,
    );

    await typePin(tester, '1357');
    await typePin(tester, '1357');

    expect(s.method, LockMethod.pin);
    expect(find.text('Сменить PIN-код'), findsOneWidget);
    expect((await s.verifyPin('1357')).status, PinStatus.ok);
  });

  testWidgets('обратно на блокировку телефона — сначала текущий PIN', (
    tester,
  ) async {
    final s = settings([AuthOutcome.success]);
    await s.setPin('1357');
    await open(tester, s);

    await tester.tap(find.text('Блокировка экрана телефона'));
    await tester.pumpAndSettle();
    expect(find.text('Введите PIN-код'), findsOneWidget);

    await typePin(tester, '1357');
    expect(s.method, LockMethod.device);
  });

  testWidgets('без блокировки экрана телефона на неё не переключиться', (
    tester,
  ) async {
    final s = settings([AuthOutcome.notAvailable]);
    await s.setPin('1357');
    await open(tester, s);

    await tester.tap(find.text('Блокировка экрана телефона'));
    await tester.pumpAndSettle();
    await typePin(tester, '1357');

    expect(s.method, LockMethod.pin);
    expect(find.textContaining('не задана блокировка экрана'), findsOneWidget);
  });

  testWidgets('переключатель скриншотов', (tester) async {
    final s = settings([AuthOutcome.success]);
    await open(tester, s);

    await tester.tap(find.text('Разрешить скриншоты'));
    await tester.pumpAndSettle();
    expect(s.allowScreenshots, isTrue);
  });
}
