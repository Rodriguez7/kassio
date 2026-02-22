import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/security/pin_hasher.dart';

void main() {
  test('hash is deterministic for same pin and salt', () async {
    final hash1 = await PinHasher.hash('1234', salt: 'testsalt');
    final hash2 = await PinHasher.hash('1234', salt: 'testsalt');
    expect(hash1, equals(hash2));
  });

  test('verify returns true for correct pin', () async {
    final hash = await PinHasher.hash('1234', salt: 'testsalt');
    final result = await PinHasher.verify('1234', hash, salt: 'testsalt');
    expect(result, isTrue);
  });

  test('verify returns false for wrong pin', () async {
    final hash = await PinHasher.hash('1234', salt: 'testsalt');
    final result = await PinHasher.verify('9999', hash, salt: 'testsalt');
    expect(result, isFalse);
  });
}
