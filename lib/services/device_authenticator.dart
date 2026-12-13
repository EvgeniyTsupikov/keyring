import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Итог проверки личности.
enum AuthOutcome {
  /// Пользователь подтвердил личность.
  success,

  /// Отмена или неудача — можно попробовать ещё раз.
  failed,

  /// На устройстве не задана блокировка экрана, или платформа не умеет
  /// проверять личность. Запереть приложение нечем.
  notAvailable,
}

/// Проверка личности средствами устройства: биометрия, PIN-код,
/// графический ключ или пароль блокировки экрана.
abstract class DeviceAuthenticator {
  Future<AuthOutcome> authenticate(String reason);
}

/// Реализация на пакете `local_auth`.
class LocalAuthDeviceAuthenticator implements DeviceAuthenticator {
  LocalAuthDeviceAuthenticator([LocalAuthentication? auth])
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<AuthOutcome> authenticate(String reason) async {
    try {
      if (!await _auth.isDeviceSupported()) {
        return AuthOutcome.notAvailable;
      }
      final ok = await _auth.authenticate(
        localizedReason: reason,
        // PIN-код и графический ключ подходят так же, как отпечаток.
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      return ok ? AuthOutcome.success : AuthOutcome.failed;
    } on LocalAuthException catch (e) {
      if (e.code == LocalAuthExceptionCode.noCredentialsSet) {
        return AuthOutcome.notAvailable;
      }
      return AuthOutcome.failed;
    } on MissingPluginException {
      // Платформа без local_auth (Linux, веб).
      return AuthOutcome.notAvailable;
    } on PlatformException {
      return AuthOutcome.failed;
    }
  }
}

/// Идёт системная проверка личности. Её окно уводит приложение в фон, и
/// `AppLockGate` не должен считать это уходом из приложения.
abstract final class AuthActivity {
  static int _running = 0;

  static bool get active => _running > 0;

  static Future<T> run<T>(Future<T> Function() action) async {
    _running++;
    try {
      return await action();
    } finally {
      _running--;
    }
  }
}
