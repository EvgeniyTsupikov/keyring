import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

/// Хеш PIN-кода: PBKDF2-HMAC-SHA256 со случайной солью.
///
/// Формат строки: `pbkdf2-sha256$<итерации>$<соль base64>$<хеш base64>`.
/// Сам PIN нигде не сохраняется.
class PinHasher {
  const PinHasher({this.iterations = defaultIterations});

  static const int defaultIterations = 120000;
  static const String _scheme = 'pbkdf2-sha256';

  /// Число итераций для новых хешей.
  final int iterations;

  Future<String> hash(String pin) async {
    final random = Random.secure();
    final salt = Uint8List.fromList(
      List.generate(16, (_) => random.nextInt(256)),
    );
    final digest = await _derive(pin, salt, iterations);
    return '$_scheme\$$iterations\$${base64.encode(salt)}\$${base64.encode(digest)}';
  }

  /// Проверка PIN-кода. Неизвестный формат — всегда `false`.
  Future<bool> verify(String pin, String stored) async {
    final parts = stored.split('\$');
    if (parts.length != 4 || parts[0] != _scheme) return false;
    final rounds = int.tryParse(parts[1]);
    if (rounds == null || rounds <= 0) return false;
    final salt = base64.decode(parts[2]);
    final expected = base64.decode(parts[3]);
    final actual = await _derive(pin, salt, rounds);
    return _constantTimeEquals(actual, expected);
  }

  static Future<Uint8List> _derive(String pin, Uint8List salt, int rounds) {
    // Большое число итераций считается в отдельном изоляте, чтобы не
    // подвешивать интерфейс; малое (в тестах) — сразу.
    if (rounds < 10000) return Future.value(_pbkdf2(pin, salt, rounds));
    return Isolate.run(() => _pbkdf2(pin, salt, rounds));
  }

  static Uint8List _pbkdf2(String pin, Uint8List salt, int rounds) {
    final derivator = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
      ..init(Pbkdf2Parameters(salt, rounds, 32));
    return derivator.process(Uint8List.fromList(utf8.encode(pin)));
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
