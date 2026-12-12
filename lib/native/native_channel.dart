import 'package:flutter/services.dart';

import '../services/debug_log.dart';

/// Канал к нативной части Android (`MainActivity.kt`).
class NativeChannel {
  static const MethodChannel _channel = MethodChannel(
    'com.example.keyring/native',
  );

  /// Запрет скриншотов и записи экрана (`FLAG_SECURE`).
  ///
  /// На других платформах ничего не делает.
  static Future<void> setSecureScreen(bool secure) async {
    try {
      await _channel.invokeMethod<void>('setSecureScreen', {'secure': secure});
    } on MissingPluginException {
      // Не Android — запрета скриншотов нет.
    } on PlatformException catch (e) {
      DebugLog.instance.error('setSecureScreen', e);
    }
  }
}
