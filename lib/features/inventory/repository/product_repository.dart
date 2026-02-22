import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../data/product_data_source.dart';

class ProductRepository {
  final ProductDataSource _source;
  static const _uuid = Uuid();

  ProductRepository(this._source);

  Future<List<Product>> getProducts(String shopId) =>
      _source.getProducts(shopId);

  Future<List<Product>> getLowStockProducts(String shopId) =>
      _source.getLowStockProducts(shopId);

  Future<String> addProduct({
    required String shopId,
    required String name,
    required double sellPrice,
    String category = 'General',
    double? costPrice,
    int initialStock = 0,
    int lowStockThreshold = 5,
    String? barcode,
  }) {
    final id = _uuid.v4();
    return _source.insertProduct(ProductsCompanion.insert(
      id: id,
      shopId: shopId,
      name: name,
      sellPrice: sellPrice,
      category: Value(category),
      costPrice: Value(costPrice),
      stockQty: Value(initialStock),
      lowStockThreshold: Value(lowStockThreshold),
      barcode: Value(barcode),
    ));
  }

  Future<void> decrementStock(String productId, int qty) =>
      _source.decrementStock(productId, qty);

  Future<void> adjustStock({
    required String productId,
    required int qtyChange,
    required String reason,
    required String userId,
    required String shopId,
  }) async {
    await _source.decrementStock(productId, -qtyChange);
    // Stock adjustment record written by SalesRepository
  }
}
