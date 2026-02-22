import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../features/auth/providers/auth_providers.dart';
import '../data/product_data_source.dart';
import '../repository/product_repository.dart';

final productDataSourceProvider = Provider<ProductDataSource>(
  (ref) => ProductDataSource(ref.watch(databaseProvider)),
);

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepository(ref.watch(productDataSourceProvider)),
);

final productsProvider = FutureProvider.family<List<Product>, String>(
  (ref, shopId) => ref.watch(productRepositoryProvider).getProducts(shopId),
);

final lowStockProvider = FutureProvider.family<List<Product>, String>(
  (ref, shopId) =>
      ref.watch(productRepositoryProvider).getLowStockProducts(shopId),
);
