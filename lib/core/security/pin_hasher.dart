import 'dart:convert';
import 'package:cryptography/cryptography.dart';

class PinHasher {
  static final _argon2 = Argon2id(
    parallelism: 1,
    memory: 65536, // 64MB
    iterations: 3,
    hashLength: 32,
  );

  static Future<String> hash(String pin, {required String salt}) async {
    final secretKey = SecretKey(utf8.encode(pin));
    final nonce = utf8.encode(salt.padRight(8).substring(0, 8));
    final output = await _argon2.deriveKey(secretKey: secretKey, nonce: nonce);
    final bytes = await output.extractBytes();
    return base64Encode(bytes);
  }

  static Future<bool> verify(
      String pin, String hash, {required String salt}) async {
    final computed = await PinHasher.hash(pin, salt: salt);
    return computed == hash;
  }
}
