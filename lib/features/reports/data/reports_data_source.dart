import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';

class DailySummary {
  final double totalSales;
  final int transactionCount;
  final double? grossProfit;
  final List<TopProduct> topProducts;
  final int lowStockCount;

  DailySummary({
    required this.totalSales,
    required this.transactionCount,
    this.grossProfit,
    required this.topProducts,
    required this.lowStockCount,
  });

  double get avgTransaction =>
      transactionCount > 0 ? totalSales / transactionCount : 0;
}

class TopProduct {
  final String name;
  final int totalQty;
  final double totalRevenue;
  TopProduct(
      {required this.name,
      required this.totalQty,
      required this.totalRevenue});
}

class ReportsDataSource {
  final AppDatabase _db;
  ReportsDataSource(this._db);

  Future<DailySummary> getDailySummary(String shopId, DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));

    // Get sales for the day
    final sales = await (_db.select(_db.sales)
          ..where((s) =>
              s.shopId.equals(shopId) &
              s.voidedAt.isNull() &
              s.createdAt.isBiggerOrEqualValue(start) &
              s.createdAt.isSmallerThanValue(end)))
        .get();

    final totalSales = sales.fold(0.0, (s, sale) => s + sale.totalAmount);
    final transactionCount = sales.length;

    // Top products
    final saleIds = sales.map((s) => s.id).toList();
    final topProducts = <TopProduct>[];

    if (saleIds.isNotEmpty) {
      final items = await (_db.select(_db.saleItems)
            ..where((i) => i.saleId.isIn(saleIds)))
          .get();

      // Group by productId
      final Map<String, _ProductAgg> agg = {};
      for (final item in items) {
        agg.update(
          item.productId,
          (v) => _ProductAgg(
              productId: item.productId,
              totalQty: v.totalQty + item.qty,
              totalRevenue: v.totalRevenue + item.subtotal),
          ifAbsent: () => _ProductAgg(
              productId: item.productId,
              totalQty: item.qty,
              totalRevenue: item.subtotal),
        );
      }

      // Fetch product names
      final productIds = agg.keys.toList();
      final products = await (_db.select(_db.products)
            ..where((p) => p.id.isIn(productIds)))
          .get();
      final productMap = {for (final p in products) p.id: p};

      final sorted = agg.values.toList()
        ..sort((a, b) => b.totalRevenue.compareTo(a.totalRevenue));

      topProducts.addAll(sorted.take(5).map((a) => TopProduct(
            name: productMap[a.productId]?.name ?? 'Inconnu',
            totalQty: a.totalQty,
            totalRevenue: a.totalRevenue,
          )));
    }

    // Gross profit (only if cost prices available)
    double? grossProfit;
    if (saleIds.isNotEmpty) {
      final items = await (_db.select(_db.saleItems)
            ..where((i) => i.saleId.isIn(saleIds)))
          .get();
      double profit = 0;
      bool hasCostData = false;
      for (final item in items) {
        final product = await (_db.select(_db.products)
              ..where((p) => p.id.equals(item.productId)))
            .getSingleOrNull();
        if (product?.costPrice != null) {
          hasCostData = true;
          profit += (item.unitPrice - product!.costPrice!) * item.qty;
        }
      }
      if (hasCostData) grossProfit = profit;
    }

    // Low stock count — filter in Dart to avoid column-vs-column SQL comparison
    final allProducts = await (_db.select(_db.products)
          ..where((p) => p.shopId.equals(shopId) & p.deletedAt.isNull()))
        .get();
    final lowStockCount =
        allProducts.where((p) => p.stockQty <= p.lowStockThreshold).length;

    return DailySummary(
      totalSales: totalSales,
      transactionCount: transactionCount,
      grossProfit: grossProfit,
      topProducts: topProducts,
      lowStockCount: lowStockCount,
    );
  }
}

class _ProductAgg {
  final String productId;
  final int totalQty;
  final double totalRevenue;
  _ProductAgg(
      {required this.productId,
      required this.totalQty,
      required this.totalRevenue});
}
