import '../data/reports_data_source.dart';

export '../data/reports_data_source.dart' show DailySummary, TopProduct;

class ReportsRepository {
  final ReportsDataSource _source;
  ReportsRepository(this._source);

  Future<DailySummary> getDailySummary(String shopId, DateTime date) =>
      _source.getDailySummary(shopId, date);
}
