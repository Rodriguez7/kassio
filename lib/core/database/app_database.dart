import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart';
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
  AppDatabase(String encryptionKey) : super(_openDatabase(encryptionKey));

  AppDatabase.forTesting(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openDatabase(String encryptionKey) {
    if (Platform.isAndroid) {
      open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
    }
    return driftDatabase(
      name: 'kay_pos',
      native: DriftNativeOptions(
        databasePath: () async {
          // Path resolved by drift_flutter
          return 'kay_pos.db';
        },
        shareAcrossIsolates: true,
      ),
    );
    // TODO: Pass encryption key via PRAGMA key after open
    // See: https://drift.simonbinder.eu/docs/platforms/encryption/
  }
}
