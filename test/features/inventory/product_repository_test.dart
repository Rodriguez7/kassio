import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';
import 'package:kay_pos/features/inventory/data/product_data_source.dart';
import 'package:kay_pos/features/inventory/repository/product_repository.dart';

void main() {
  late AppDatabase db;
  late ProductRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = ProductRepository(ProductDataSource(db));
  });
  tearDown(() => db.close());

  test('add product and retrieve it', () async {
    await repo.addProduct(
      shopId: 'shop1',
      name: 'Coca-Cola',
      sellPrice: 0.5,
      category: 'Boissons',
    );
    final products = await repo.getProducts('shop1');
    expect(products.length, 1);
    expect(products.first.name, 'Coca-Cola');
  });

  test('decrement stock', () async {
    await repo.addProduct(
        shopId: 'shop1', name: 'Test', sellPrice: 1.0, initialStock: 10);
    final products = await repo.getProducts('shop1');
    await repo.decrementStock(products.first.id, 3);
    final updated = await repo.getProducts('shop1');
    expect(updated.first.stockQty, 7);
  });
}
