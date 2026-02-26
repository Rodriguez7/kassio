import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';
import 'package:drift/drift.dart' hide isNull;

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('shops table has receipt_config column (nullable)', () async {
    final shop = await db.into(db.shops).insertReturning(ShopsCompanion.insert(
      id: 's1',
      name: 'Test Shop',
      ownerId: 'u1',
    ));
    expect(shop.receiptConfig, isNull);
  });

  test('shops table has last_receipt_no column (default 0)', () async {
    final shop = await db.into(db.shops).insertReturning(ShopsCompanion.insert(
      id: 's2',
      name: 'Test Shop 2',
      ownerId: 'u2',
    ));
    expect(shop.lastReceiptNo, 0);
  });
}
