import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/models/user_permissions.dart';
import '../data/local_auth_data_source.dart';
import '../../receipt/models/receipt_template.dart';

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

  Future<void> signUp(String email, String password) async {
    await Supabase.instance.client.auth.signUp(
      email: email,
      password: password,
    );
  }

  Future<String> createOwner({
    required String name,
    required String email,
    required String pin,
    String currency = 'USD',
  }) async {
    final supabaseUser = Supabase.instance.client.auth.currentUser;
    final shopId = _uuid.v4();

    // Create owner user first to get userId
    final userId = await _local.createOwner(
      name: name,
      email: email,
      pin: pin,
      shopId: shopId,
      supabaseUid: supabaseUser?.id,
    );

    // Create shop row with ownerId now that we have it
    await _local.createShop(
      shopId: shopId,
      name: name,
      ownerId: userId,
      currency: currency,
    );

    await _local.seedCategories(shopId);
    return userId;
  }

  Future<String> createStaff({
    required String name,
    required String pin,
    required String shopId,
    required String role,
    UserPermissions? permissions,
  }) => _local.createStaff(
        name: name,
        pin: pin,
        shopId: shopId,
        role: role,
        permissionsJson: (permissions ?? UserPermissions.fromRole(role)).toJson(),
      );

  Future<ReceiptTemplate> getReceiptTemplate(String shopId) =>
      _local.getReceiptTemplate(shopId);

  Future<void> saveReceiptTemplate(String shopId, ReceiptTemplate template) =>
      _local.saveReceiptTemplate(shopId, template);

  Future<void> updateShop(String shopId, {String? name, String? currency}) =>
      _local.updateShop(shopId, name: name, currency: currency);

  Future<void> updateShopName(String shopId, String name) =>
      _local.updateShopName(shopId, name);
}
