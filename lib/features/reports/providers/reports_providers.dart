import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/auth/providers/auth_providers.dart';
import '../data/reports_data_source.dart';
import '../repository/reports_repository.dart';

final reportsDataSourceProvider = Provider<ReportsDataSource>(
  (ref) => ReportsDataSource(ref.watch(databaseProvider)),
);

final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => ReportsRepository(ref.watch(reportsDataSourceProvider)),
);

final dailySummaryProvider = FutureProvider.family<DailySummary, String>(
  (ref, shopId) =>
      ref.watch(reportsRepositoryProvider).getDailySummary(shopId, DateTime.now()),
);
