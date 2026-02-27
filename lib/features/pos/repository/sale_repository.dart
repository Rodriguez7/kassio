import '../data/sale_data_source.dart';
import '../../../core/database/app_database.dart';

export '../data/sale_data_source.dart' show SaleLineItem;

class SaleRepository {
  final SaleDataSource _source;
  SaleRepository(this._source);

  Future<({String saleId, int receiptNo})> recordSale({
    required String shopId,
    required String userId,
    required List<SaleLineItem> items,
    required double cashTendered,
  }) =>
      _source.insertSaleWithItems(
          shopId: shopId, userId: userId, items: items);

  Future<List<Sale>> getSalesForDate(String shopId, DateTime date) =>
      _source.getSalesForDate(shopId, date);
}
