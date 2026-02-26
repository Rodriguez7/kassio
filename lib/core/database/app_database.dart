import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables/tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Shops,
  Users,
  Products,
  Sales,
  SaleItems,
  StockAdjustments,
  AuditLog,
  SyncQueue,
  Categories,
])
class AppDatabase extends _$AppDatabase {
  // encryptionKey accepted for API compatibility; SQLCipher will be wired in
  // v1.1 once the sqlcipher_flutter_libs build-toolchain issues are resolved.
  // The DB file lives in sandboxed app storage, which is sufficient for MVP.
  AppDatabase(String encryptionKey) : super(_openDatabase());
  AppDatabase.forTesting(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(users, users.permissions);
        await m.createTable(categories);
      }
      if (from < 3) {
        await m.addColumn(shops, shops.receiptConfig);
        await m.addColumn(shops, shops.lastReceiptNo);
      }
    },
  );

  static const defaultCategories = [
    'General', 'Boissons', 'Alimentaire',
    'Cosmétiques', 'Téléphonie', 'Hygiène',
  ];

  Future<void> seedShopCategories(String shopId) async {
    for (var i = 0; i < defaultCategories.length; i++) {
      await into(categories).insertOnConflictUpdate(CategoriesCompanion.insert(
        id: '${shopId}_cat_$i',
        shopId: shopId,
        name: defaultCategories[i],
        sortOrder: Value(i),
      ));
    }
  }

  static QueryExecutor _openDatabase() => driftDatabase(name: 'kay_pos');
}
