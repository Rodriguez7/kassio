import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';
import 'package:kay_pos/features/auth/data/local_auth_data_source.dart';
import 'package:kay_pos/features/receipt/models/receipt_template.dart';

AppDatabase _testDb() => AppDatabase.forTesting(NativeDatabase.memory());

void main() {
  late AppDatabase db;
  late LocalAuthDataSource ds;

  setUp(() {
    db = _testDb();
    ds = LocalAuthDataSource(db);
  });
  tearDown(() => db.close());

  test('createShop inserts a shop row with currency', () async {
    await ds.createShop(
      shopId: 'shop1',
      name: 'Ma Boutique',
      ownerId: 'user1',
      currency: 'CDF',
    );
    final shop = await ds.getShopById('shop1');
    expect(shop, isNotNull);
    expect(shop!.currency, 'CDF');
    expect(shop.name, 'Ma Boutique');
  });

  test('getShopById returns null for unknown id', () async {
    final shop = await ds.getShopById('missing');
    expect(shop, isNull);
  });

  test('createShop stores ownerId correctly', () async {
    await ds.createShop(
      shopId: 'shop2',
      name: 'Shop2',
      ownerId: 'user2',
      currency: 'USD',
    );
    final shop = await ds.getShopById('shop2');
    expect(shop!.ownerId, 'user2');
  });

  test('getReceiptTemplate returns defaults when receipt_config is null', () async {
    const shopId = 's_receipt';
    const ownerId = 'u_receipt';
    await ds.createShop(shopId: shopId, name: 'Test', ownerId: ownerId, currency: 'USD');
    final template = await ds.getReceiptTemplate(shopId);
    expect(template.showCashierName, isTrue);
    expect(template.address, isNull);
    expect(template.shopName, 'Test');
  });

  test('saveReceiptTemplate persists and can be retrieved', () async {
    const shopId = 's_save';
    const ownerId = 'u_save';
    await ds.createShop(shopId: shopId, name: 'SaveShop', ownerId: ownerId, currency: 'USD');
    final template = ReceiptTemplate(
      shopName: 'SaveShop',
      address: '1 Rue Test',
      showCashierName: false,
      showReceiptNumber: true,
      showDate: true,
    );
    await ds.saveReceiptTemplate(shopId, template);
    final loaded = await ds.getReceiptTemplate(shopId);
    expect(loaded.address, '1 Rue Test');
    expect(loaded.showCashierName, isFalse);
  });
}
