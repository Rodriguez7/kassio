import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';

class ProductDataSource {
  final AppDatabase _db;
  static const _uuid = Uuid();

  ProductDataSource(this._db);

  Future<List<Product>> getProducts(String shopId) =>
      (_db.select(_db.products)
            ..where((p) => p.shopId.equals(shopId) & p.deletedAt.isNull()))
          .get();

  Future<String> insertProduct(ProductsCompanion product) async {
    await _db.into(_db.products).insert(product);
    return product.id.value;
  }

  Future<void> updateProduct(ProductsCompanion product) =>
      (_db.update(_db.products)
            ..where((p) => p.id.equals(product.id.value)))
          .write(product);

  Future<void> decrementStock(String productId, int qty) =>
      _db.transaction(() async {
        final product = await (_db.select(_db.products)
              ..where((p) => p.id.equals(productId)))
            .getSingle();
        await (_db.update(_db.products)
              ..where((p) => p.id.equals(productId)))
            .write(ProductsCompanion(
          stockQty: Value(product.stockQty - qty),
          updatedAt: Value(DateTime.now()),
        ));
      });

  Future<List<Product>> getLowStockProducts(String shopId) async {
    final all = await getProducts(shopId);
    return all.where((p) => p.stockQty <= p.lowStockThreshold).toList();
  }
}
