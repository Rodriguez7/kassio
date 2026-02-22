import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';
import 'package:kay_pos/features/pos/data/sale_data_source.dart';
import 'package:kay_pos/features/pos/repository/sale_repository.dart';
import 'package:kay_pos/features/inventory/data/product_data_source.dart';
import 'package:kay_pos/features/inventory/repository/product_repository.dart';
import 'package:kay_pos/features/reports/data/reports_data_source.dart';
import 'package:kay_pos/features/reports/repository/reports_repository.dart';

void main() {
  late AppDatabase db;
  late ReportsRepository reports;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final productRepo = ProductRepository(ProductDataSource(db));
    final saleRepo = SaleRepository(SaleDataSource(db));
    reports = ReportsRepository(ReportsDataSource(db));

    await productRepo.addProduct(
        shopId: 'shop1',
        name: 'Coca',
        sellPrice: 0.5,
        costPrice: 0.3,
        initialStock: 20);
    final products = await productRepo.getProducts('shop1');

    await saleRepo.recordSale(
      shopId: 'shop1',
      userId: 'user1',
      items: [
        SaleLineItem(
            productId: products.first.id,
            name: 'Coca',
            qty: 4,
            unitPrice: 0.5)
      ],
      cashTendered: 2.0,
    );
  });
  tearDown(() => db.close());

  test('daily summary totals are correct', () async {
    final summary = await reports.getDailySummary('shop1', DateTime.now());
    expect(summary.totalSales, closeTo(2.0, 0.01));
    expect(summary.transactionCount, 1);
    expect(summary.grossProfit, closeTo(0.8, 0.01)); // 4 * (0.5 - 0.3)
  });
}
