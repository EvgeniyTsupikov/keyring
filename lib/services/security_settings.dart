import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../native/native_channel.dart';
import 'debug_log.dart';
import 'device_authenticator.dart';
import 'pin_hasher.dart';

/// Чем подтверждается вход.
enum LockMethod {
  /// Блокировка экрана телефона: биометрия, PIN, пароль, графический ключ.
  device,

  /// Отдельный PIN-код Ключницы.
  pin,
}

/// Итог проверки PIN-кода.
enum PinStatus { ok, wrong, lockedOut, notSet }

class PinCheck {
  const PinCheck(
    this.status, {
    this.attemptsLeft = 0,
    this.wait = Duration.zero,
  });

  final PinStatus status;

  /// Сколько попыток осталось до паузы (для [PinStatus.wrong]).
  final int attemptsLeft;

  /// Сколько ждать (для [PinStatus.lockedOut]).
  final Duration wait;
}

/// Настройки безопасности: защита входа, способ входа, PIN-код, скриншоты.
///
/// Защита и PIN хранятся в защищённом хранилище (как ключ шифрования).
/// Разрешение скриншотов — в `SharedPreferences` под ключом
/// [allowScreenshotsKey]: его читает `MainActivity.kt` ещё до первого кадра.
class SecuritySettings extends ChangeNotifier {
  SecuritySettings({
    DeviceAuthenticator? authenticator,
    this.pinHasher = const PinHasher(),
    DateTime Function()? clock,
  }) : authenticator = authenticator ?? LocalAuthDeviceAuthenticator(),
       _clock = clock ?? DateTime.now;

  final DeviceAuthenticator authenticator;
  final PinHasher pinHasher;
  final DateTime Function() _clock;

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _lockEnabledKey = 'lock_enabled';
  static const String _lockMethodKey = 'lock_method';
  static const String _pinHashKey = 'app_pin_hash';
  static const String _failedKey = 'pin_failed_attempts';
  static const String _lockoutsKey = 'pin_lockouts';
  static const String _lockoutUntilKey = 'pin_lockout_until';

  /// Ключ в `SharedPreferences` (в Android — `flutter.allowScreenshots`).
  static const String allowScreenshotsKey = 'allowScreenshots';

  /// Неверных попыток подряд до паузы.
  static const int maxAttempts = 5;
  static const Duration baseLockout = Duration(seconds: 30);
  static const Duration maxLockout = Duration(minutes: 15);

  static const int minPinLength = 4;
  static const int maxPinLength = 8;

  bool _lockEnabled = true;
  LockMethod _method = LockMethod.device;
  bool _allowScreenshots = false;

  bool get lockEnabled => _lockEnabled;
  LockMethod get method => _method;
  bool get allowScreenshots => _allowScreenshots;

  /// Загрузка при запуске. Ошибка чтения — остаются строгие значения по
  /// умолчанию (защита включена, вход через блокировку телефона).
  Future<void> load() async {
    try {
      final enabled = await _storage.read(key: _lockEnabledKey);
      final method = await _storage.read(key: _lockMethodKey);
      final pinHash = await _storage.read(key: _pinHashKey);
      _lockEnabled = enabled != 'false';
      // PIN выбран, но хеша нет — PIN-ом войти нельзя, возвращаемся к телефону.
      _method = method == LockMethod.pin.name && pinHash != null
          ? LockMethod.pin
          : LockMethod.device;
    } catch (e) {
      DebugLog.instance.error('Чтение настроек безопасности', e);
    }
    final prefs = await SharedPreferences.getInstance();
    _allowScreenshots = prefs.getBool(allowScreenshotsKey) ?? false;
    DebugLog.instance.add(
      'Безопасность: защита ${_lockEnabled ? 'вкл' : 'выкл'}, способ ${_method.name}, '
      'скриншоты ${_allowScreenshots ? 'разрешены' : 'запрещены'}',
    );
    notifyListeners();
  }

  Future<void> setLockEnabled(bool value) async {
    await _storage.write(key: _lockEnabledKey, value: value.toString());
    _lockEnabled = value;
    DebugLog.instance.add('Защита входа ${value ? 'включена' : 'выключена'}');
    notifyListeners();
  }

  /// Вход через блокировку телефона; отдельный PIN удаляется.
  Future<void> useDeviceLock() async {
    await _storage.write(key: _lockMethodKey, value: LockMethod.device.name);
    await _storage.delete(key: _pinHashKey);
    await _resetAttempts();
    _method = LockMethod.device;
    DebugLog.instance.add('Способ входа: блокировка телефона');
    notifyListeners();
  }

  /// Сохраняет новый PIN-код и делает его способом входа.
  Future<void> setPin(String pin) async {
    if (!isValidPin(pin)) {
      throw ArgumentError('PIN must be $minPinLength–$maxPinLength digits');
    }
    final hash = await pinHasher.hash(pin);
    await _storage.write(key: _pinHashKey, value: hash);
    await _storage.write(key: _lockMethodKey, value: LockMethod.pin.name);
    await _resetAttempts();
    _method = LockMethod.pin;
    DebugLog.instance.add('Способ входа: PIN-код (задан новый)');
    notifyListeners();
  }

  static bool isValidPin(String pin) =>
      pin.length >= minPinLength &&
      pin.length <= maxPinLength &&
      RegExp(r'^\d+$').hasMatch(pin);

  /// Сколько ещё ждать после серии неверных попыток.
  Future<Duration> lockoutRemaining() async {
    final until = int.tryParse(
      await _storage.read(key: _lockoutUntilKey) ?? '',
    );
    if (until == null) return Duration.zero;
    final left = DateTime.fromMillisecondsSinceEpoch(
      until,
    ).difference(_clock());
    return left.isNegative ? Duration.zero : left;
  }

  /// Проверка PIN-кода с ограничением попыток. Счётчики хранятся на диске,
  /// поэтому перезапуск приложения паузу не снимает.
  Future<PinCheck> verifyPin(String pin) async {
    final stored = await _storage.read(key: _pinHashKey);
    if (stored == null) return const PinCheck(PinStatus.notSet);

    final wait = await lockoutRemaining();
    if (wait > Duration.zero) {
      return PinCheck(PinStatus.lockedOut, wait: wait);
    }

    if (await pinHasher.verify(pin, stored)) {
      await _resetAttempts();
      return const PinCheck(PinStatus.ok);
    }

    final failed =
        (int.tryParse(await _storage.read(key: _failedKey) ?? '') ?? 0) + 1;
    DebugLog.instance.add('Неверный PIN-код (попытка $failed из $maxAttempts)');
    if (failed < maxAttempts) {
      await _storage.write(key: _failedKey, value: '$failed');
      return PinCheck(PinStatus.wrong, attemptsLeft: maxAttempts - failed);
    }

    // Серия исчерпана: пауза, каждая следующая вдвое длиннее.
    final lockouts =
        int.tryParse(await _storage.read(key: _lockoutsKey) ?? '') ?? 0;
    final seconds = min(
      baseLockout.inSeconds * pow(2, lockouts).toInt(),
      maxLockout.inSeconds,
    );
    final pause = Duration(seconds: seconds);
    await _storage.write(key: _failedKey, value: '0');
    await _storage.write(key: _lockoutsKey, value: '${lockouts + 1}');
    await _storage.write(
      key: _lockoutUntilKey,
      value: '${_clock().add(pause).millisecondsSinceEpoch}',
    );
    DebugLog.instance.add('PIN-код: пауза ${pause.inSeconds} с');
    return PinCheck(PinStatus.lockedOut, wait: pause);
  }

  /// Разрешить или запретить скриншоты; применяется сразу.
  Future<void> setAllowScreenshots(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(allowScreenshotsKey, value);
    _allowScreenshots = value;
    await NativeChannel.setSecureScreen(!value);
    DebugLog.instance.add('Скриншоты ${value ? 'разрешены' : 'запрещены'}');
    notifyListeners();
  }

  Future<void> _resetAttempts() async {
    await _storage.delete(key: _failedKey);
    await _storage.delete(key: _lockoutsKey);
    await _storage.delete(key: _lockoutUntilKey);
  }
}
