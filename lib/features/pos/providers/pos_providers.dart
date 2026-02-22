import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/auth/providers/auth_providers.dart';
import '../data/sale_data_source.dart';
import '../repository/sale_repository.dart';

final saleDataSourceProvider = Provider<SaleDataSource>(
  (ref) => SaleDataSource(ref.watch(databaseProvider)),
);

final saleRepositoryProvider = Provider<SaleRepository>(
  (ref) => SaleRepository(ref.watch(saleDataSourceProvider)),
);
