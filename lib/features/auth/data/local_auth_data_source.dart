import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/security/pin_hasher.dart';
import '../../receipt/models/receipt_template.dart';

class LocalAuthDataSource {
  final AppDatabase _db;
  static const _uuid = Uuid();

  LocalAuthDataSource(this._db);

  Future<User?> getUserById(String id) =>
      (_db.select(_db.users)..where((u) => u.id.equals(id))).getSingleOrNull();

  Future<List<User>> getAllUsers() =>
      _db.select(_db.users).get();

  Future<String> createOwner({
    required String name,
    required String email,
    required String pin,
    required String shopId,
    String? supabaseUid,
  }) async {
    final id = _uuid.v4();
    final salt = id.substring(0, 8);
    final pinHash = await PinHasher.hash(pin, salt: salt);
    await _db.into(_db.users).insert(UsersCompanion.insert(
      id: id,
      name: name,
      email: Value(email),
      pinHash: pinHash,
      shopId: shopId,
      role: 'owner',
      supabaseUid: Value(supabaseUid),
    ));
    return id;
  }

  Future<String> createStaff({
    required String name,
    required String pin,
    required String shopId,
    required String role,
    String? permissionsJson,
  }) async {
    final id = _uuid.v4();
    final salt = id.substring(0, 8);
    final pinHash = await PinHasher.hash(pin, salt: salt);
    await _db.into(_db.users).insert(UsersCompanion.insert(
      id: id,
      name: name,
      pinHash: pinHash,
      shopId: shopId,
      role: role,
      permissions: Value(permissionsJson),
    ));
    return id;
  }

  Future<bool> verifyPin(String userId, String pin) async {
    final user = await getUserById(userId);
    if (user == null) return false;
    final salt = userId.substring(0, 8);
    return PinHasher.verify(pin, user.pinHash, salt: salt);
  }

  Future<void> seedCategories(String shopId) =>
      _db.seedShopCategories(shopId);

  Future<void> createShop({
    required String shopId,
    required String name,
    required String ownerId,
    required String currency,
  }) =>
      _db.into(_db.shops).insert(ShopsCompanion.insert(
            id: shopId,
            name: name,
            ownerId: ownerId,
            currency: Value(currency),
          ));

  Future<Shop?> getShopById(String id) =>
      (_db.select(_db.shops)..where((s) => s.id.equals(id))).getSingleOrNull();

  Future<ReceiptTemplate> getReceiptTemplate(String shopId) async {
    final shop = await getShopById(shopId);
    return ReceiptTemplate.fromJson(shop?.receiptConfig, shopName: shop?.name ?? '');
  }

  Future<void> saveReceiptTemplate(String shopId, ReceiptTemplate template) =>
      (_db.update(_db.shops)..where((s) => s.id.equals(shopId)))
          .write(ShopsCompanion(receiptConfig: Value(template.toJson())));

  Future<void> updateShop(String shopId, {String? name, String? currency}) =>
      (_db.update(_db.shops)..where((s) => s.id.equals(shopId)))
          .write(ShopsCompanion(
            name: name != null ? Value(name) : const Value.absent(),
            currency: currency != null ? Value(currency) : const Value.absent(),
          ));

  Future<void> updateShopName(String shopId, String name) =>
      updateShop(shopId, name: name);
}
