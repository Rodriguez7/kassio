import 'package:drift/native.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';
import 'package:kay_pos/features/auth/data/local_auth_data_source.dart';
import 'package:kay_pos/features/pos/data/sale_data_source.dart';

void main() {
  late AppDatabase db;
  late SaleDataSource source;
  late LocalAuthDataSource authSource;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    source = SaleDataSource(db);
    authSource = LocalAuthDataSource(db);
    await authSource.createShop(shopId: 'shop1', name: 'Test Shop', ownerId: 'u1', currency: 'USD');
    await authSource.createOwner(name: 'Owner', email: 'e@e.com', pin: '1234', shopId: 'shop1');
    await db.into(db.products).insert(ProductsCompanion.insert(
      id: 'p1', shopId: 'shop1', name: 'Coca', sellPrice: 1.0, stockQty: const Value(10),
    ));
  });
  tearDown(() => db.close());

  test('insertSaleWithItems returns saleId and receiptNo starting at 1', () async {
    final result = await source.insertSaleWithItems(
      shopId: 'shop1',
      userId: 'u1',
      items: [SaleLineItem(productId: 'p1', name: 'Coca', qty: 2, unitPrice: 1.0)],
    );
    expect(result.saleId, isNotEmpty);
    expect(result.receiptNo, 1);
  });

  test('receiptNo increments on each sale', () async {
    final r1 = await source.insertSaleWithItems(
      shopId: 'shop1', userId: 'u1',
      items: [SaleLineItem(productId: 'p1', name: 'Coca', qty: 1, unitPrice: 1.0)],
    );
    await db.into(db.products).insert(ProductsCompanion.insert(
      id: 'p2', shopId: 'shop1', name: 'Fanta', sellPrice: 1.0, stockQty: const Value(10),
    ));
    final r2 = await source.insertSaleWithItems(
      shopId: 'shop1', userId: 'u1',
      items: [SaleLineItem(productId: 'p2', name: 'Fanta', qty: 1, unitPrice: 1.0)],
    );
    expect(r2.receiptNo, r1.receiptNo + 1);
  });
}
