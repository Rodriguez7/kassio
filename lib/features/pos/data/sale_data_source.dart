import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';

class SaleLineItem {
  final String productId;
  final String name;
  final int qty;
  final double unitPrice;
  SaleLineItem(
      {required this.productId,
      required this.name,
      required this.qty,
      required this.unitPrice});
}

class SaleDataSource {
  final AppDatabase _db;
  static const _uuid = Uuid();

  SaleDataSource(this._db);

  Future<({String saleId, int receiptNo})> insertSaleWithItems({
    required String shopId,
    required String userId,
    required List<SaleLineItem> items,
  }) async {
    final saleId = _uuid.v4();
    final total = items.fold(0.0, (s, i) => s + i.qty * i.unitPrice);
    int receiptNo = 0;

    await _db.transaction(() async {
      // Increment receipt number
      final shop = await (_db.select(_db.shops)
            ..where((s) => s.id.equals(shopId)))
          .getSingleOrNull();
      receiptNo = (shop?.lastReceiptNo ?? 0) + 1;
      await (_db.update(_db.shops)..where((s) => s.id.equals(shopId)))
          .write(ShopsCompanion(lastReceiptNo: Value(receiptNo)));

      // Insert sale
      await _db.into(_db.sales).insert(SalesCompanion.insert(
        id: saleId,
        shopId: shopId,
        userId: userId,
        totalAmount: total,
      ));

      // Insert sale items + decrement stock
      for (final item in items) {
        await _db.into(_db.saleItems).insert(SaleItemsCompanion.insert(
          id: _uuid.v4(),
          saleId: saleId,
          productId: item.productId,
          qty: item.qty,
          unitPrice: item.unitPrice,
          subtotal: item.qty * item.unitPrice,
        ));

        final product = await (_db.select(_db.products)
              ..where((p) => p.id.equals(item.productId)))
            .getSingle();
        await (_db.update(_db.products)
              ..where((p) => p.id.equals(item.productId)))
            .write(ProductsCompanion(
          stockQty: Value(product.stockQty - item.qty),
          updatedAt: Value(DateTime.now()),
        ));
      }

      // Append to sync queue
      await _db.into(_db.syncQueue).insert(SyncQueueCompanion.insert(
        id: _uuid.v4(),
        entityTable: 'sales',
        recordId: saleId,
        operation: 'insert',
        payload: '{}',
      ));
    });

    return (saleId: saleId, receiptNo: receiptNo);
  }

  Future<List<Sale>> getSalesForDate(String shopId, DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return (_db.select(_db.sales)
          ..where((s) =>
              s.shopId.equals(shopId) &
              s.voidedAt.isNull() &
              s.createdAt.isBiggerOrEqualValue(start) &
              s.createdAt.isSmallerThanValue(end)))
        .get();
  }
}
