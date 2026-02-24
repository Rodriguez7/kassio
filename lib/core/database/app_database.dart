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
])
class AppDatabase extends _$AppDatabase {
  // encryptionKey accepted for API compatibility; SQLCipher will be wired in
  // v1.1 once the sqlcipher_flutter_libs build-toolchain issues are resolved.
  // The DB file lives in sandboxed app storage, which is sufficient for MVP.
  AppDatabase(String encryptionKey) : super(_openDatabase());

  AppDatabase.forTesting(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openDatabase() {
    return driftDatabase(name: 'kay_pos');
  }
}
