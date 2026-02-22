import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';

AppDatabase createTestDatabase() {
  return AppDatabase.forTesting(NativeDatabase.memory());
}

void main() {
  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  test('can insert and read a product', () async {
    await db.into(db.products).insert(ProductsCompanion.insert(
          id: '123',
          shopId: 'shop1',
          name: 'Coca-Cola',
          sellPrice: 0.5,
        ));

    final products = await db.select(db.products).get();
    expect(products.length, 1);
    expect(products.first.name, 'Coca-Cola');
  });
}
