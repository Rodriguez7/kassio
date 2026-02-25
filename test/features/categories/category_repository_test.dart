import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';
import 'package:kay_pos/features/categories/data/category_data_source.dart';
import 'package:kay_pos/features/categories/repository/category_repository.dart';

void main() {
  late AppDatabase db;
  late CategoryRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = CategoryRepository(CategoryDataSource(db));
  });

  tearDown(() => db.close());

  test('add and list categories for a shop', () async {
    await repo.addCategory(shopId: 'shop1', name: 'Fruits');
    await repo.addCategory(shopId: 'shop1', name: 'Légumes');
    final cats = await repo.getCategories('shop1');
    expect(cats.map((c) => c.name), containsAll(['Fruits', 'Légumes']));
  });

  test('rename category', () async {
    final id = await repo.addCategory(shopId: 'shop1', name: 'OldName');
    await repo.renameCategory(id, 'NewName');
    final cats = await repo.getCategories('shop1');
    expect(cats.first.name, 'NewName');
  });

  test('delete category', () async {
    final id = await repo.addCategory(shopId: 'shop1', name: 'ToDelete');
    await repo.deleteCategory(id);
    final cats = await repo.getCategories('shop1');
    expect(cats.where((c) => c.id == id), isEmpty);
  });
}
