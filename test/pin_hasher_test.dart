import 'package:flutter_test/flutter_test.dart';
import 'package:keyring/services/pin_hasher.dart';

void main() {
  const hasher = PinHasher(iterations: 1000);

  test('верный PIN проходит, неверный — нет', () async {
    final stored = await hasher.hash('2468');
    expect(await hasher.verify('2468', stored), isTrue);
    expect(await hasher.verify('2469', stored), isFalse);
    expect(await hasher.verify('', stored), isFalse);
  });

  test('сам PIN не хранится, соль случайная', () async {
    final a = await hasher.hash('2468');
    final b = await hasher.hash('2468');
    expect(a, isNot(contains('2468')));
    expect(a, isNot(equals(b)));
    expect(a, startsWith('pbkdf2-sha256\$1000\$'));
  });

  test('испорченная строка хеша — всегда отказ', () async {
    expect(await hasher.verify('2468', 'garbage'), isFalse);
    expect(await hasher.verify('2468', 'md5\$1\$AA==\$AA=='), isFalse);
  });

  test('рабочее число итераций считается в отдельном изоляте', () async {
    const real = PinHasher();
    final stored = await real.hash('2468');
    expect(
      stored,
      startsWith('pbkdf2-sha256\$${PinHasher.defaultIterations}\$'),
    );
    expect(await real.verify('2468', stored), isTrue);
  });
}
