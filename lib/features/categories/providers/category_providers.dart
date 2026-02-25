import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_providers.dart';
import '../data/category_data_source.dart';
import '../repository/category_repository.dart';
import '../../../core/database/app_database.dart';

final categoryDataSourceProvider = Provider<CategoryDataSource>(
  (ref) => CategoryDataSource(ref.watch(databaseProvider)),
);

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => CategoryRepository(ref.watch(categoryDataSourceProvider)),
);

final categoriesProvider = FutureProvider.family<List<Category>, String>(
  (ref, shopId) => ref.watch(categoryRepositoryProvider).getCategories(shopId),
);
