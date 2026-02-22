import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';
import 'package:kay_pos/features/pos/data/sale_data_source.dart';
import 'package:kay_pos/features/pos/repository/sale_repository.dart';
import 'package:kay_pos/features/inventory/data/product_data_source.dart';
import 'package:kay_pos/features/inventory/repository/product_repository.dart';

void main() {
  late AppDatabase db;
  late SaleRepository saleRepo;
  late ProductRepository productRepo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    saleRepo = SaleRepository(SaleDataSource(db));
    productRepo = ProductRepository(ProductDataSource(db));
  });
  tearDown(() => db.close());

  test('record sale decrements stock atomically', () async {
    await productRepo.addProduct(
        shopId: 'shop1', name: 'Coca', sellPrice: 0.5, initialStock: 10);
    final products = await productRepo.getProducts('shop1');
    final product = products.first;

    await saleRepo.recordSale(
      shopId: 'shop1',
      userId: 'user1',
      items: [
        SaleLineItem(
            productId: product.id, name: 'Coca', qty: 3, unitPrice: 0.5)
      ],
      cashTendered: 2.0,
    );

    final updated = await productRepo.getProducts('shop1');
    expect(updated.first.stockQty, 7);

    final sales = await saleRepo.getSalesForDate('shop1', DateTime.now());
    expect(sales.length, 1);
    expect(sales.first.totalAmount, 1.5);
  });
}
