import '../../../core/database/app_database.dart';
import '../data/category_data_source.dart';

class CategoryRepository {
  final CategoryDataSource _source;
  CategoryRepository(this._source);

  Future<List<Category>> getCategories(String shopId) =>
      _source.getCategories(shopId);

  Future<String> addCategory({required String shopId, required String name}) =>
      _source.insertCategory(shopId, name);

  Future<void> renameCategory(String id, String name) =>
      _source.updateCategoryName(id, name);

  Future<void> deleteCategory(String id) => _source.deleteCategory(id);
}
