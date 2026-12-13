import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keyring/services/device_authenticator.dart';
import 'package:keyring/services/pin_hasher.dart';
import 'package:keyring/services/security_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DateTime now;

  SecuritySettings create() => SecuritySettings(
    authenticator: FakeAuthenticator([AuthOutcome.success]),
    pinHasher: const PinHasher(iterations: 1000),
    clock: () => now,
  );

  setUp(() {
    now = DateTime(2026, 12, 12, 12);
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  test(
    'по умолчанию: защита включена, вход через телефон, скриншоты запрещены',
    () async {
      final s = create();
      await s.load();
      expect(s.lockEnabled, isTrue);
      expect(s.method, LockMethod.device);
      expect(s.allowScreenshots, isFalse);
    },
  );

  test('настройки переживают перезапуск', () async {
    final s = create();
    await s.setPin('1234');
    await s.setLockEnabled(false);
    await s.setAllowScreenshots(true);

    final again = create();
    await again.load();
    expect(again.method, LockMethod.pin);
    expect(again.lockEnabled, isFalse);
    expect(again.allowScreenshots, isTrue);
  });

  test('PIN: верный проходит, неверный уменьшает число попыток', () async {
    final s = create();
    await s.setPin('1234');

    final wrong = await s.verifyPin('0000');
    expect(wrong.status, PinStatus.wrong);
    expect(wrong.attemptsLeft, SecuritySettings.maxAttempts - 1);

    expect((await s.verifyPin('1234')).status, PinStatus.ok);
    // После верного счётчик сброшен.
    expect(
      (await s.verifyPin('0000')).attemptsLeft,
      SecuritySettings.maxAttempts - 1,
    );
  });

  test('после 5 ошибок — пауза 30 с, во время паузы даже верный не проходит; '
      'следующая пауза вдвое длиннее', () async {
    final s = create();
    await s.setPin('1234');

    PinCheck last = const PinCheck(PinStatus.ok);
    for (var i = 0; i < SecuritySettings.maxAttempts; i++) {
      last = await s.verifyPin('0000');
    }
    expect(last.status, PinStatus.lockedOut);
    expect(last.wait, const Duration(seconds: 30));
    expect((await s.verifyPin('1234')).status, PinStatus.lockedOut);

    // Перезапуск паузу не снимает.
    final restarted = create();
    await restarted.load();
    expect(await restarted.lockoutRemaining(), const Duration(seconds: 30));

    now = now.add(const Duration(seconds: 31));
    for (var i = 0; i < SecuritySettings.maxAttempts; i++) {
      last = await s.verifyPin('0000');
    }
    expect(last.wait, const Duration(seconds: 60));

    now = now.add(const Duration(seconds: 61));
    expect((await s.verifyPin('1234')).status, PinStatus.ok);
  });

  test('переход на блокировку телефона удаляет PIN', () async {
    final s = create();
    await s.setPin('1234');
    await s.useDeviceLock();
    expect(s.method, LockMethod.device);
    expect((await s.verifyPin('1234')).status, PinStatus.notSet);
  });

  test('PIN — только 4–8 цифр', () async {
    final s = create();
    expect(() => s.setPin('123'), throwsArgumentError);
    expect(() => s.setPin('123456789'), throwsArgumentError);
    expect(() => s.setPin('12a4'), throwsArgumentError);
  });

  test('скриншоты: значение лежит там, где его читает Android', () async {
    await create().setAllowScreenshots(true);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('allowScreenshots'), isTrue);
  });
}
