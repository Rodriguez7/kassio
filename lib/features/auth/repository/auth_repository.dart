import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../data/local_auth_data_source.dart';

class AuthRepository {
  final LocalAuthDataSource _local;
  final FlutterSecureStorage _secureStorage;
  static const _uuid = Uuid();
  static const _failedAttemptsKey = 'failed_attempts_';
  static const _maxAttempts = 5;

  AuthRepository(this._local, this._secureStorage);

  Future<List<User>> getDeviceUsers() => _local.getAllUsers();

  Future<bool> verifyPin(String userId, String pin) async {
    final attemptsKey = '$_failedAttemptsKey$userId';
    final attemptsStr = await _secureStorage.read(key: attemptsKey) ?? '0';
    final attempts = int.parse(attemptsStr);

    if (attempts >= _maxAttempts) return false;

    final valid = await _local.verifyPin(userId, pin);
    if (valid) {
      await _secureStorage.delete(key: attemptsKey);
    } else {
      await _secureStorage.write(
          key: attemptsKey, value: '${attempts + 1}');
    }
    return valid;
  }

  Future<bool> isLocked(String userId) async {
    final attemptsStr = await _secureStorage.read(
        key: '$_failedAttemptsKey$userId') ?? '0';
    return int.parse(attemptsStr) >= _maxAttempts;
  }

  Future<void> sendOtp(String email) async {
    await Supabase.instance.client.auth.signInWithOtp(email: email);
  }

  Future<bool> verifyOtp(String email, String otp) async {
    try {
      final res = await Supabase.instance.client.auth.verifyOTP(
        email: email,
        token: otp,
        type: OtpType.email,
      );
      return res.user != null;
    } catch (_) {
      return false;
    }
  }

  Future<String> createOwnerAfterOtp({
    required String name,
    required String email,
    required String pin,
  }) async {
    final supabaseUser = Supabase.instance.client.auth.currentUser;
    final shopId = _uuid.v4();

    await _createShop(shopId, name);

    return _local.createOwner(
      name: name,
      email: email,
      pin: pin,
      shopId: shopId,
      supabaseUid: supabaseUser?.id,
    );
  }

  Future<void> _createShop(String shopId, String ownerName) async {
    // Injected via provider — simplified here
  }

  Future<String> createStaff({
    required String name,
    required String pin,
    required String shopId,
    required String role,
  }) => _local.createStaff(
        name: name, pin: pin, shopId: shopId, role: role);
}
