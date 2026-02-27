import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';
import 'package:kay_pos/features/auth/data/local_auth_data_source.dart';

void main() {
  late AppDatabase db;
  late LocalAuthDataSource ds;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    ds = LocalAuthDataSource(db);
  });
  tearDown(() => db.close());

  test('updateShopName persists new name', () async {
    const shopId = 'shop-1';
    // Insert a minimal shop row
    await ds.createShop(shopId: shopId, name: 'Old Name', ownerId: 'u1', currency: 'USD');
    await ds.updateShopName(shopId, 'Boutique Mama Marie');
    final shop = await ds.getShopById(shopId);
    expect(shop?.name, 'Boutique Mama Marie');
  });
}
