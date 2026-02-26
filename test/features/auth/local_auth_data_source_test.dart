import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';
import 'package:kay_pos/features/auth/data/local_auth_data_source.dart';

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
}
