import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';

class CategoryDataSource {
  final AppDatabase _db;
  static const _uuid = Uuid();

  CategoryDataSource(this._db);

  Future<List<Category>> getCategories(String shopId) =>
      (_db.select(_db.categories)
        ..where((c) => c.shopId.equals(shopId))
        ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]))
          .get();

  Future<String> insertCategory(String shopId, String name) async {
    final id = _uuid.v4();
    await _db.into(_db.categories).insert(CategoriesCompanion.insert(
      id: id,
      shopId: shopId,
      name: name,
    ));
    return id;
  }

  Future<void> updateCategoryName(String id, String name) =>
      (_db.update(_db.categories)..where((c) => c.id.equals(id)))
          .write(CategoriesCompanion(name: Value(name)));

  Future<void> deleteCategory(String id) =>
      (_db.delete(_db.categories)..where((c) => c.id.equals(id))).go();
}
