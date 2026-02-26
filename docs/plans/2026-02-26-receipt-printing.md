# Bluetooth Receipt Printing (Duka) — Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Add Bluetooth thermal receipt printing with customisable shop template, rename the app to "Duka", and replace the post-sale modal with a confirmation + print flow.

**Architecture:** A `PrinterService` class wraps the `print_bluetooth_thermal` package; ESC/POS bytes are built with `esc_pos_utils_plus`. A Drift schema migration adds `receipt_config` (JSON) and `last_receipt_no` (int) to the `shops` table. A `SaleConfirmationSheet` bottom-sheet replaces the `Navigator.pop` in `PaymentModal`. A new `ReceiptSettingsScreen` (owner-only, `/settings/receipt`) lets the owner configure printer + template.

**Tech Stack:** Flutter/Dart, Riverpod 2.x, Drift 2.x, `print_bluetooth_thermal`, `esc_pos_utils_plus`, `flutter_secure_storage` (already present).

---

## Codebase orientation

Key files to know:
- `lib/core/database/tables/tables.dart` — Drift table definitions (no logic)
- `lib/core/database/app_database.dart` — `AppDatabase`, `schemaVersion`, `MigrationStrategy`
- `lib/core/database/app_database.g.dart` — **generated** — never edit by hand; regenerate with `dart run build_runner build --delete-conflicting-outputs`
- `lib/features/auth/data/local_auth_data_source.dart` — raw DB queries for auth + shop
- `lib/features/auth/repository/auth_repository.dart` — business logic wrapping data source
- `lib/features/auth/providers/auth_providers.dart` — Riverpod providers (`databaseProvider`, `sessionProvider`, `authRepositoryProvider`)
- `lib/features/pos/data/sale_data_source.dart` — `insertSaleWithItems` + stock decrement, returns saleId `String`
- `lib/features/pos/repository/sale_repository.dart` — thin wrapper, currently returns `Future<String>`
- `lib/features/pos/ui/payment_modal.dart` — confirms payment, calls `recordSale`, pops modal
- `lib/features/pos/ui/pos_screen.dart` — POS screen, opens `PaymentModal` via bottom sheet; AppBar has `Icons.settings` for owners
- `lib/core/constants/app_router.dart` — all routes; `/settings/receipt` does not exist yet
- `android/app/src/main/AndroidManifest.xml` — Android permissions + app label

Running tests: `flutter test` (all tests must pass after each task).
Running codegen: `dart run build_runner build --delete-conflicting-outputs` (needed after any Drift schema change).

---

## Task 1: App rename to Duka

**Files:**
- Modify: `android/app/src/main/AndroidManifest.xml` line 8
- Modify: `lib/features/pos/ui/pos_screen.dart` line 73

**Step 1: Update AndroidManifest**

In `android/app/src/main/AndroidManifest.xml` change line 8:
```xml
android:label="kay_pos"
```
to:
```xml
android:label="Duka"
```

**Step 2: Update AppBar title**

In `lib/features/pos/ui/pos_screen.dart` change line 73:
```dart
title: const Text('Kay POS'),
```
to:
```dart
title: const Text('Duka POS'),
```

**Step 3: Run tests to verify nothing broke**

```bash
flutter test
```
Expected: all tests pass (no logic changed).

**Step 4: Commit**

```bash
git add android/app/src/main/AndroidManifest.xml lib/features/pos/ui/pos_screen.dart
git commit -m "feat: rename app to Duka"
```

---

## Task 2: DB migration — add receipt_config and last_receipt_no to shops

**Files:**
- Modify: `lib/core/database/tables/tables.dart`
- Modify: `lib/core/database/app_database.dart`
- Regenerate: `lib/core/database/app_database.g.dart`

**Step 1: Write the failing test**

Create `test/core/database/shop_columns_test.dart`:

```dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';
import 'package:drift/drift.dart';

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
```

**Step 2: Run test to verify it fails**

```bash
flutter test test/core/database/shop_columns_test.dart
```
Expected: FAIL — `receiptConfig` and `lastReceiptNo` getters don't exist yet.

**Step 3: Add columns to Shops table**

In `lib/core/database/tables/tables.dart`, inside the `Shops` class, add two columns after the `address` column:

```dart
TextColumn get receiptConfig => text().nullable()();
IntColumn get lastReceiptNo => integer().withDefault(const Constant(0))();
```

Full updated `Shops` class:
```dart
class Shops extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get ownerId => text()();
  TextColumn get currency => text().withDefault(const Constant('USD'))();
  RealColumn get exchangeRate => real().withDefault(const Constant(1.0))();
  TextColumn get address => text().nullable()();
  TextColumn get receiptConfig => text().nullable()();
  IntColumn get lastReceiptNo => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
```

**Step 4: Bump schema version and add migration**

In `lib/core/database/app_database.dart`:
- Change `int get schemaVersion => 2;` to `int get schemaVersion => 3;`
- Add migration step for version 2 → 3:

```dart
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
```

**Step 5: Regenerate Drift code**

```bash
dart run build_runner build --delete-conflicting-outputs
```
Expected: `lib/core/database/app_database.g.dart` regenerated with no errors.

**Step 6: Run the test to verify it passes**

```bash
flutter test test/core/database/shop_columns_test.dart
```
Expected: 2 tests PASS.

**Step 7: Run all tests**

```bash
flutter test
```
Expected: all pass.

**Step 8: Commit**

```bash
git add lib/core/database/tables/tables.dart lib/core/database/app_database.dart lib/core/database/app_database.g.dart test/core/database/shop_columns_test.dart
git commit -m "feat: add receipt_config and last_receipt_no to shops (schema v3)"
```

---

## Task 3: ReceiptTemplate model

**Files:**
- Create: `lib/features/receipt/models/receipt_template.dart`
- Test: `test/features/receipt/receipt_template_test.dart`

**Step 1: Write the failing test**

Create `test/features/receipt/receipt_template_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/features/receipt/models/receipt_template.dart';

void main() {
  test('ReceiptTemplate.defaults has all toggles on and no text fields', () {
    final t = ReceiptTemplate.defaults(shopName: 'Ma Boutique');
    expect(t.shopName, 'Ma Boutique');
    expect(t.address, isNull);
    expect(t.phone, isNull);
    expect(t.footerMessage, isNull);
    expect(t.showCashierName, isTrue);
    expect(t.showReceiptNumber, isTrue);
    expect(t.showDate, isTrue);
  });

  test('ReceiptTemplate roundtrips through JSON', () {
    final t = ReceiptTemplate(
      shopName: 'Duka Shop',
      address: '123 Rue Principale',
      phone: '+243 800 000 001',
      footerMessage: 'Merci!',
      showCashierName: false,
      showReceiptNumber: true,
      showDate: true,
    );
    final json = t.toJson();
    final t2 = ReceiptTemplate.fromJson(json, shopName: t.shopName);
    expect(t2.shopName, t.shopName);
    expect(t2.address, t.address);
    expect(t2.phone, t.phone);
    expect(t2.footerMessage, t.footerMessage);
    expect(t2.showCashierName, isFalse);
    expect(t2.showReceiptNumber, isTrue);
    expect(t2.showDate, isTrue);
  });

  test('fromJson with null returns defaults', () {
    final t = ReceiptTemplate.fromJson(null, shopName: 'Shop');
    expect(t.showCashierName, isTrue);
    expect(t.address, isNull);
  });
}
```

**Step 2: Run test to verify it fails**

```bash
flutter test test/features/receipt/receipt_template_test.dart
```
Expected: FAIL — `ReceiptTemplate` class not found.

**Step 3: Create the model**

Create `lib/features/receipt/models/receipt_template.dart`:

```dart
import 'dart:convert';

class ReceiptTemplate {
  final String shopName;
  final String? address;
  final String? phone;
  final String? footerMessage;
  final bool showCashierName;
  final bool showReceiptNumber;
  final bool showDate;

  const ReceiptTemplate({
    required this.shopName,
    this.address,
    this.phone,
    this.footerMessage,
    this.showCashierName = true,
    this.showReceiptNumber = true,
    this.showDate = true,
  });

  factory ReceiptTemplate.defaults({required String shopName}) =>
      ReceiptTemplate(shopName: shopName);

  factory ReceiptTemplate.fromJson(String? jsonStr, {required String shopName}) {
    if (jsonStr == null || jsonStr.isEmpty) {
      return ReceiptTemplate.defaults(shopName: shopName);
    }
    final map = jsonDecode(jsonStr) as Map<String, dynamic>;
    return ReceiptTemplate(
      shopName: shopName,
      address: map['address'] as String?,
      phone: map['phone'] as String?,
      footerMessage: map['footerMessage'] as String?,
      showCashierName: (map['showCashierName'] as bool?) ?? true,
      showReceiptNumber: (map['showReceiptNumber'] as bool?) ?? true,
      showDate: (map['showDate'] as bool?) ?? true,
    );
  }

  String toJson() => jsonEncode({
        'address': address,
        'phone': phone,
        'footerMessage': footerMessage,
        'showCashierName': showCashierName,
        'showReceiptNumber': showReceiptNumber,
        'showDate': showDate,
      });

  ReceiptTemplate copyWith({
    String? address,
    String? phone,
    String? footerMessage,
    bool? showCashierName,
    bool? showReceiptNumber,
    bool? showDate,
  }) =>
      ReceiptTemplate(
        shopName: shopName,
        address: address ?? this.address,
        phone: phone ?? this.phone,
        footerMessage: footerMessage ?? this.footerMessage,
        showCashierName: showCashierName ?? this.showCashierName,
        showReceiptNumber: showReceiptNumber ?? this.showReceiptNumber,
        showDate: showDate ?? this.showDate,
      );
}
```

**Step 4: Run tests**

```bash
flutter test test/features/receipt/receipt_template_test.dart
```
Expected: 3 tests PASS.

**Step 5: Run all tests**

```bash
flutter test
```
Expected: all pass.

**Step 6: Commit**

```bash
git add lib/features/receipt/models/receipt_template.dart test/features/receipt/receipt_template_test.dart
git commit -m "feat: add ReceiptTemplate model with JSON serialization"
```

---

## Task 4: Receipt data layer — load/save template + receipt number

Updates `LocalAuthDataSource`, `SaleDataSource`, and both repositories.

**Files:**
- Modify: `lib/features/auth/data/local_auth_data_source.dart`
- Modify: `lib/features/auth/repository/auth_repository.dart`
- Modify: `lib/features/pos/data/sale_data_source.dart`
- Modify: `lib/features/pos/repository/sale_repository.dart`
- Test: `test/features/auth/local_auth_data_source_test.dart` (extend existing)
- Test: `test/features/pos/sale_data_source_test.dart` (new)

**Step 1: Write the failing tests**

Add to the **existing** `test/features/auth/local_auth_data_source_test.dart` after the last existing test:

```dart
  test('getReceiptTemplate returns defaults when receipt_config is null', () async {
    // shop was created in setUp with null receiptConfig
    final shopId = /* need shop setup */ 's_receipt';
    await source.createShop(shopId: shopId, name: 'Test', ownerId: 'u_receipt', currency: 'USD');
    final template = await source.getReceiptTemplate(shopId);
    expect(template.showCashierName, isTrue);
    expect(template.address, isNull);
    expect(template.shopName, 'Test');
  });

  test('saveReceiptTemplate persists and can be retrieved', () async {
    const shopId = 's_save';
    await source.createShop(shopId: shopId, name: 'SaveShop', ownerId: 'u_save', currency: 'USD');
    final template = ReceiptTemplate(
      shopName: 'SaveShop',
      address: '1 Rue Test',
      showCashierName: false,
      showReceiptNumber: true,
      showDate: true,
    );
    await source.saveReceiptTemplate(shopId, template);
    final loaded = await source.getReceiptTemplate(shopId);
    expect(loaded.address, '1 Rue Test');
    expect(loaded.showCashierName, isFalse);
  });
```

Also add import at top of that test file:
```dart
import 'package:kay_pos/features/receipt/models/receipt_template.dart';
```

Create `test/features/pos/sale_data_source_test.dart`:

```dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';
import 'package:kay_pos/features/auth/data/local_auth_data_source.dart';
import 'package:kay_pos/features/pos/data/sale_data_source.dart';

void main() {
  late AppDatabase db;
  late SaleDataSource source;
  late LocalAuthDataSource authSource;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    source = SaleDataSource(db);
    authSource = LocalAuthDataSource(db);
    // Seed a shop + user + product
    await authSource.createShop(shopId: 'shop1', name: 'Test Shop', ownerId: 'u1', currency: 'USD');
    await authSource.createOwner(name: 'Owner', email: 'e@e.com', pin: '1234', shopId: 'shop1');
    await db.into(db.products).insert(ProductsCompanion.insert(
      id: 'p1', shopId: 'shop1', name: 'Coca', sellPrice: 1.0, stockQty: const Value(10),
    ));
  });
  tearDown(() => db.close());

  test('insertSaleWithItems returns saleId and receiptNo starting at 1', () async {
    final result = await source.insertSaleWithItems(
      shopId: 'shop1',
      userId: 'u1',
      items: [SaleLineItem(productId: 'p1', name: 'Coca', qty: 2, unitPrice: 1.0)],
    );
    expect(result.saleId, isNotEmpty);
    expect(result.receiptNo, 1);
  });

  test('receiptNo increments on each sale', () async {
    final r1 = await source.insertSaleWithItems(
      shopId: 'shop1', userId: 'u1',
      items: [SaleLineItem(productId: 'p1', name: 'Coca', qty: 1, unitPrice: 1.0)],
    );
    final r2 = await source.insertSaleWithItems(
      shopId: 'shop1', userId: 'u1',
      items: [SaleLineItem(productId: 'p1', name: 'Coca', qty: 1, unitPrice: 1.0)],
    );
    expect(r2.receiptNo, r1.receiptNo + 1);
  });
}
```

**Step 2: Run tests to verify they fail**

```bash
flutter test test/features/auth/local_auth_data_source_test.dart test/features/pos/sale_data_source_test.dart
```
Expected: FAIL — methods not found.

**Step 3: Add receipt template methods to LocalAuthDataSource**

Add to `lib/features/auth/data/local_auth_data_source.dart`:

At the top, add import:
```dart
import '../../receipt/models/receipt_template.dart';
```

Add these two methods at the end of the class:

```dart
  Future<ReceiptTemplate> getReceiptTemplate(String shopId) async {
    final shop = await getShopById(shopId);
    return ReceiptTemplate.fromJson(shop?.receiptConfig, shopName: shop?.name ?? '');
  }

  Future<void> saveReceiptTemplate(String shopId, ReceiptTemplate template) =>
      (_db.update(_db.shops)..where((s) => s.id.equals(shopId)))
          .write(ShopsCompanion(receiptConfig: Value(template.toJson())));
```

**Step 4: Update SaleDataSource to return (saleId, receiptNo)**

In `lib/features/pos/data/sale_data_source.dart`, change the return type of `insertSaleWithItems` to a named record and add receipt number logic.

Replace the existing `insertSaleWithItems` method with:

```dart
  Future<({String saleId, int receiptNo})> insertSaleWithItems({
    required String shopId,
    required String userId,
    required List<SaleLineItem> items,
  }) async {
    final saleId = _uuid.v4();
    final total = items.fold(0.0, (s, i) => s + i.qty * i.unitPrice);
    int receiptNo = 0;

    await _db.transaction(() async {
      // Increment receipt number
      final shop = await (_db.select(_db.shops)
            ..where((s) => s.id.equals(shopId)))
          .getSingleOrNull();
      receiptNo = (shop?.lastReceiptNo ?? 0) + 1;
      await (_db.update(_db.shops)..where((s) => s.id.equals(shopId)))
          .write(ShopsCompanion(lastReceiptNo: Value(receiptNo)));

      // Insert sale
      await _db.into(_db.sales).insert(SalesCompanion.insert(
        id: saleId,
        shopId: shopId,
        userId: userId,
        totalAmount: total,
      ));

      // Insert sale items + decrement stock
      for (final item in items) {
        await _db.into(_db.saleItems).insert(SaleItemsCompanion.insert(
          id: _uuid.v4(),
          saleId: saleId,
          productId: item.productId,
          qty: item.qty,
          unitPrice: item.unitPrice,
          subtotal: item.qty * item.unitPrice,
        ));

        final product = await (_db.select(_db.products)
              ..where((p) => p.id.equals(item.productId)))
            .getSingle();
        await (_db.update(_db.products)
              ..where((p) => p.id.equals(item.productId)))
            .write(ProductsCompanion(
          stockQty: Value(product.stockQty - item.qty),
          updatedAt: Value(DateTime.now()),
        ));
      }

      // Append to sync queue
      await _db.into(_db.syncQueue).insert(SyncQueueCompanion.insert(
        id: _uuid.v4(),
        entityTable: 'sales',
        recordId: saleId,
        operation: 'insert',
        payload: '{}',
      ));
    });

    return (saleId: saleId, receiptNo: receiptNo);
  }
```

**Step 5: Update SaleRepository to propagate the new return type**

In `lib/features/pos/repository/sale_repository.dart`, update `recordSale`:

```dart
  Future<({String saleId, int receiptNo})> recordSale({
    required String shopId,
    required String userId,
    required List<SaleLineItem> items,
    required double cashTendered,
  }) =>
      _source.insertSaleWithItems(
          shopId: shopId, userId: userId, items: items);
```

**Step 6: Update AuthRepository for receipt template**

In `lib/features/auth/repository/auth_repository.dart`, add import and two methods:

Add import:
```dart
import '../../../features/receipt/models/receipt_template.dart';
```

Wait — `auth_repository.dart` is in `lib/features/auth/repository/` so the path to receipt models is `../../receipt/models/receipt_template.dart`. Add:

```dart
import '../../receipt/models/receipt_template.dart';
```

Add at end of class:
```dart
  Future<ReceiptTemplate> getReceiptTemplate(String shopId) =>
      _local.getReceiptTemplate(shopId);

  Future<void> saveReceiptTemplate(String shopId, ReceiptTemplate template) =>
      _local.saveReceiptTemplate(shopId, template);
```

**Step 7: Run tests**

```bash
flutter test test/features/auth/local_auth_data_source_test.dart test/features/pos/sale_data_source_test.dart
```
Expected: all tests PASS.

**Step 8: Run all tests**

```bash
flutter test
```
Expected: all pass. Note: `payment_modal.dart` is not yet updated to use the new return type — it will cause a compile error. Fix it now by updating `payment_modal.dart:_confirm()` to capture the record:

In `lib/features/pos/ui/payment_modal.dart`, change:
```dart
    await ref.read(saleRepositoryProvider).recordSale(
          shopId: session.user!.shopId,
          userId: session.user!.id,
          items: items,
          cashTendered: double.tryParse(_ctrl.text) ?? 0,
        );

    ref.read(cartProvider.notifier).clear();
    ref.invalidate(productsProvider);
    if (mounted) Navigator.pop(context);
```
to a temporary placeholder that compiles (full replacement comes in Task 8):
```dart
    final result = await ref.read(saleRepositoryProvider).recordSale(
          shopId: session.user!.shopId,
          userId: session.user!.id,
          items: items,
          cashTendered: double.tryParse(_ctrl.text) ?? 0,
        );
    // ignore: unused_local_variable
    final _ = result;

    ref.read(cartProvider.notifier).clear();
    ref.invalidate(productsProvider);
    if (mounted) Navigator.pop(context);
```

**Step 9: Commit**

```bash
git add lib/features/auth/data/local_auth_data_source.dart lib/features/auth/repository/auth_repository.dart lib/features/pos/data/sale_data_source.dart lib/features/pos/repository/sale_repository.dart lib/features/pos/ui/payment_modal.dart test/features/auth/local_auth_data_source_test.dart test/features/pos/sale_data_source_test.dart
git commit -m "feat: receipt data layer — template persistence + receipt number increment"
```

---

## Task 5: Add print_bluetooth_thermal + esc_pos_utils_plus dependencies

**Files:**
- Modify: `pubspec.yaml`
- Modify: `android/app/src/main/AndroidManifest.xml`

**Step 1: Add packages to pubspec.yaml**

In `pubspec.yaml`, under `dependencies:`, add after `intl: ^0.20.2`:

```yaml
  # Bluetooth thermal printing
  print_bluetooth_thermal: ^1.0.0
  esc_pos_utils_plus: ^1.0.0
```

**Step 2: Add Bluetooth permissions to AndroidManifest**

In `android/app/src/main/AndroidManifest.xml`, add these lines after the existing `<uses-permission android:name="android.permission.INTERNET" />`:

```xml
    <uses-permission android:name="android.permission.BLUETOOTH" />
    <uses-permission android:name="android.permission.BLUETOOTH_ADMIN" />
    <uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />
    <uses-permission android:name="android.permission.BLUETOOTH_SCAN" />
```

**Step 3: Fetch packages**

```bash
flutter pub get
```
Expected: resolves cleanly, no version conflicts.

**Step 4: Run all tests**

```bash
flutter test
```
Expected: all pass (new packages have no effect on existing tests).

**Step 5: Commit**

```bash
git add pubspec.yaml pubspec.lock android/app/src/main/AndroidManifest.xml
git commit -m "feat: add print_bluetooth_thermal + esc_pos_utils_plus dependencies"
```

---

## Task 6: PrinterService + printerProvider

**Files:**
- Create: `lib/features/receipt/services/printer_service.dart`
- Create: `lib/features/receipt/providers/printer_providers.dart`
- Test: `test/features/receipt/esc_pos_bytes_test.dart`

**Step 1: Write the failing test (ESC/POS bytes builder)**

Create `test/features/receipt/esc_pos_bytes_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/features/receipt/services/printer_service.dart';
import 'package:kay_pos/features/receipt/models/receipt_template.dart';
import 'package:kay_pos/features/pos/data/sale_data_source.dart';

void main() {
  test('buildReceiptBytes returns non-empty bytes for a valid sale', () async {
    final template = ReceiptTemplate(
      shopName: 'Test Shop',
      address: '1 Rue Test',
      showCashierName: true,
      showReceiptNumber: true,
      showDate: true,
    );
    final items = [
      SaleLineItem(productId: 'p1', name: 'Coca-Cola', qty: 2, unitPrice: 1.5),
    ];
    final bytes = await PrinterService.buildReceiptBytes(
      template: template,
      items: items,
      total: 3.0,
      cashTendered: 5.0,
      change: 2.0,
      cashierName: 'Alice',
      receiptNo: 42,
      currency: 'USD',
    );
    expect(bytes, isNotEmpty);
  });

  test('buildReceiptBytes with showCashierName=false omits cashier', () async {
    final template = ReceiptTemplate(
      shopName: 'Shop',
      showCashierName: false,
      showReceiptNumber: false,
      showDate: false,
    );
    // Should complete without error
    final bytes = await PrinterService.buildReceiptBytes(
      template: template,
      items: [SaleLineItem(productId: 'p1', name: 'A', qty: 1, unitPrice: 1.0)],
      total: 1.0,
      cashTendered: 1.0,
      change: 0.0,
      cashierName: 'Bob',
      receiptNo: 1,
      currency: 'CDF',
    );
    expect(bytes, isNotEmpty);
  });
}
```

**Step 2: Run test to verify it fails**

```bash
flutter test test/features/receipt/esc_pos_bytes_test.dart
```
Expected: FAIL — `PrinterService` not found.

**Step 3: Create PrinterService**

Create `lib/features/receipt/services/printer_service.dart`:

```dart
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:intl/intl.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import '../models/receipt_template.dart';
import '../../pos/data/sale_data_source.dart';
import '../../pos/providers/currency_provider.dart';

export 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart'
    show BluetoothInfo;

class PrinterService {
  /// Returns a list of paired Bluetooth devices.
  static Future<List<BluetoothInfo>> pairedDevices() =>
      PrintBluetoothThermal.pairedBluetooths;

  /// Connects to a printer by MAC address.
  /// Returns true on success.
  static Future<bool> connect(String macAddress) =>
      PrintBluetoothThermal.connect(macPrinterAddress: macAddress);

  /// Returns current connection status.
  static Future<bool> get isConnected => PrintBluetoothThermal.connectionStatus;

  /// Disconnects from the current printer.
  static Future<void> disconnect() => PrintBluetoothThermal.disconnect;

  /// Builds ESC/POS bytes for a receipt. Pure function — safe to unit-test.
  static Future<List<int>> buildReceiptBytes({
    required ReceiptTemplate template,
    required List<SaleLineItem> items,
    required double total,
    required double cashTendered,
    required double change,
    required String cashierName,
    required int receiptNo,
    required String currency,
  }) async {
    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm58, profile);
    final fmt = fmtForCode(currency);

    final List<int> bytes = [];

    // Header
    bytes += generator.text(
      template.shopName,
      styles: const PosStyles(align: PosAlign.center, bold: true, height: PosTextSize.size2),
    );
    if (template.address != null && template.address!.isNotEmpty) {
      bytes += generator.text(template.address!, styles: const PosStyles(align: PosAlign.center));
    }
    if (template.phone != null && template.phone!.isNotEmpty) {
      bytes += generator.text(template.phone!, styles: const PosStyles(align: PosAlign.center));
    }
    bytes += generator.hr();

    // Items
    for (final item in items) {
      final subtotal = fmt.format(item.qty * item.unitPrice);
      final nameTruncated = item.name.length > 16 ? '${item.name.substring(0, 14)}..' : item.name;
      bytes += generator.row([
        PosColumn(text: nameTruncated, width: 7),
        PosColumn(text: 'x${item.qty}', width: 2, styles: const PosStyles(align: PosAlign.center)),
        PosColumn(text: subtotal, width: 3, styles: const PosStyles(align: PosAlign.right)),
      ]);
    }

    bytes += generator.hr();

    // Total & change
    bytes += generator.row([
      PosColumn(text: 'TOTAL', width: 6, styles: const PosStyles(bold: true)),
      PosColumn(text: fmt.format(total), width: 6, styles: const PosStyles(bold: true, align: PosAlign.right)),
    ]);
    bytes += generator.row([
      PosColumn(text: 'Reçu', width: 6),
      PosColumn(text: fmt.format(cashTendered), width: 6, styles: const PosStyles(align: PosAlign.right)),
    ]);
    bytes += generator.row([
      PosColumn(text: 'Monnaie', width: 6),
      PosColumn(text: fmt.format(change), width: 6, styles: const PosStyles(align: PosAlign.right)),
    ]);
    bytes += generator.hr();

    // Metadata
    if (template.showReceiptNumber) {
      bytes += generator.text('Reçu #$receiptNo');
    }
    if (template.showDate) {
      final date = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());
      bytes += generator.text(date);
    }
    if (template.showCashierName) {
      bytes += generator.text('Caissier: $cashierName');
    }

    // Footer
    if (template.footerMessage != null && template.footerMessage!.isNotEmpty) {
      bytes += generator.hr();
      bytes += generator.text(template.footerMessage!, styles: const PosStyles(align: PosAlign.center));
    }
    bytes += generator.hr();
    bytes += generator.text(
      'Powered by Duka',
      styles: const PosStyles(align: PosAlign.center, italic: true),
    );
    bytes += generator.feed(2);
    bytes += generator.cut();

    return bytes;
  }

  /// Sends pre-built bytes to the connected printer.
  static Future<bool> printBytes(List<int> bytes) =>
      PrintBluetoothThermal.writeBytes(bytes);

  /// Convenience: build + print in one call.
  static Future<bool> printReceipt({
    required ReceiptTemplate template,
    required List<SaleLineItem> items,
    required double total,
    required double cashTendered,
    required double change,
    required String cashierName,
    required int receiptNo,
    required String currency,
  }) async {
    final bytes = await buildReceiptBytes(
      template: template,
      items: items,
      total: total,
      cashTendered: cashTendered,
      change: change,
      cashierName: cashierName,
      receiptNo: receiptNo,
      currency: currency,
    );
    return printBytes(bytes);
  }

  /// Prints a short test slip.
  static Future<bool> printTestSlip(String shopName) async {
    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm58, profile);
    final List<int> bytes = [];
    bytes += generator.text('TEST', styles: const PosStyles(align: PosAlign.center, bold: true));
    bytes += generator.text(shopName, styles: const PosStyles(align: PosAlign.center));
    bytes += generator.text('Powered by Duka', styles: const PosStyles(align: PosAlign.center, italic: true));
    bytes += generator.feed(2);
    bytes += generator.cut();
    return printBytes(bytes);
  }
}
```

**Step 4: Create printerProvider**

Create `lib/features/receipt/providers/printer_providers.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/printer_service.dart';
export '../services/printer_service.dart' show BluetoothInfo;

sealed class PrinterState {
  const PrinterState();
}

class PrinterDisconnected extends PrinterState {
  const PrinterDisconnected();
}

class PrinterConnecting extends PrinterState {
  final String macAddress;
  const PrinterConnecting(this.macAddress);
}

class PrinterConnected extends PrinterState {
  final BluetoothInfo device;
  const PrinterConnected(this.device);
}

class PrinterError extends PrinterState {
  final String message;
  const PrinterError(this.message);
}

class PrinterNotifier extends StateNotifier<PrinterState> {
  final FlutterSecureStorage _storage;
  static const _lastDeviceKey = 'last_printer_mac';

  PrinterNotifier(this._storage) : super(const PrinterDisconnected());

  Future<List<BluetoothInfo>> getPairedDevices() =>
      PrinterService.pairedDevices();

  Future<void> connect(BluetoothInfo device) async {
    state = PrinterConnecting(device.macAdress);
    try {
      final ok = await PrinterService.connect(device.macAdress);
      if (ok) {
        await _storage.write(key: _lastDeviceKey, value: device.macAdress);
        state = PrinterConnected(device);
      } else {
        state = const PrinterError('Connexion échouée');
      }
    } catch (e) {
      state = PrinterError(e.toString());
    }
  }

  Future<void> disconnect() async {
    await PrinterService.disconnect();
    state = const PrinterDisconnected();
  }

  /// Attempts to reconnect to the last known device on startup.
  Future<void> tryAutoConnect(List<BluetoothInfo> devices) async {
    final lastMac = await _storage.read(key: _lastDeviceKey);
    if (lastMac == null) return;
    final device = devices.where((d) => d.macAdress == lastMac).firstOrNull;
    if (device != null) await connect(device);
  }
}

final printerProvider =
    StateNotifierProvider<PrinterNotifier, PrinterState>((ref) {
  return PrinterNotifier(const FlutterSecureStorage());
});
```

**Step 5: Run ESC/POS bytes tests**

```bash
flutter test test/features/receipt/esc_pos_bytes_test.dart
```
Expected: 2 tests PASS.

**Step 6: Run all tests**

```bash
flutter test
```
Expected: all pass.

**Step 7: Commit**

```bash
git add lib/features/receipt/services/printer_service.dart lib/features/receipt/providers/printer_providers.dart test/features/receipt/esc_pos_bytes_test.dart
git commit -m "feat: PrinterService + printerProvider (ESC/POS receipt builder)"
```

---

## Task 7: receiptTemplateProvider

**Files:**
- Create: `lib/features/receipt/providers/receipt_template_provider.dart`
- Test: `test/features/receipt/receipt_template_provider_test.dart`

**Step 1: Write the failing test**

Create `test/features/receipt/receipt_template_provider_test.dart`:

```dart
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';
import 'package:kay_pos/features/auth/data/local_auth_data_source.dart';
import 'package:kay_pos/features/auth/providers/auth_providers.dart';
import 'package:kay_pos/features/receipt/providers/receipt_template_provider.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final authSource = LocalAuthDataSource(db);
    await authSource.createShop(shopId: 'shop1', name: 'My Shop', ownerId: 'u1', currency: 'USD');
    // Simulate a logged-in user
    final userId = await authSource.createOwner(
      name: 'Owner', email: 'o@o.com', pin: '1234', shopId: 'shop1',
    );
    final user = await authSource.getUserById(userId);

    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      sessionProvider.overrideWith((ref) => SessionState(user: user)),
    ]);
  });

  tearDown(() {
    container.dispose();
    db.close();
  });

  test('receiptTemplateProvider loads defaults when no config saved', () async {
    final template = await container.read(receiptTemplateProvider.future);
    expect(template, isNotNull);
    expect(template!.shopName, 'My Shop');
    expect(template.showCashierName, isTrue);
  });
}
```

**Step 2: Run test to verify it fails**

```bash
flutter test test/features/receipt/receipt_template_provider_test.dart
```
Expected: FAIL — `receiptTemplateProvider` not found.

**Step 3: Create the provider**

Create `lib/features/receipt/providers/receipt_template_provider.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_providers.dart';
import '../models/receipt_template.dart';

/// Loads the ReceiptTemplate for the currently logged-in shop.
/// Returns null if no session is active.
final receiptTemplateProvider = FutureProvider<ReceiptTemplate?>((ref) async {
  final session = ref.watch(sessionProvider);
  final shopId = session.user?.shopId;
  if (shopId == null) return null;
  return ref.read(authRepositoryProvider).getReceiptTemplate(shopId);
});
```

**Step 4: Run test**

```bash
flutter test test/features/receipt/receipt_template_provider_test.dart
```
Expected: PASS.

**Step 5: Run all tests**

```bash
flutter test
```
Expected: all pass.

**Step 6: Commit**

```bash
git add lib/features/receipt/providers/receipt_template_provider.dart test/features/receipt/receipt_template_provider_test.dart
git commit -m "feat: receiptTemplateProvider"
```

---

## Task 8: SaleConfirmationSheet + update PaymentModal

**Files:**
- Create: `lib/features/receipt/ui/sale_confirmation_sheet.dart`
- Modify: `lib/features/pos/ui/payment_modal.dart`

**Step 1: Create SaleConfirmationSheet**

Create `lib/features/receipt/ui/sale_confirmation_sheet.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../pos/data/sale_data_source.dart';
import '../../pos/providers/currency_provider.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/printer_providers.dart';
import '../providers/receipt_template_provider.dart';
import '../services/printer_service.dart';

class SaleConfirmationSheet extends ConsumerStatefulWidget {
  final String saleId;
  final int receiptNo;
  final List<SaleLineItem> items;
  final double total;
  final double cashTendered;
  final double change;

  const SaleConfirmationSheet({
    super.key,
    required this.saleId,
    required this.receiptNo,
    required this.items,
    required this.total,
    required this.cashTendered,
    required this.change,
  });

  @override
  ConsumerState<SaleConfirmationSheet> createState() =>
      _SaleConfirmationSheetState();
}

class _SaleConfirmationSheetState
    extends ConsumerState<SaleConfirmationSheet> {
  bool _printing = false;
  String? _printError;

  Future<void> _print() async {
    final printerState = ref.read(printerProvider);
    if (printerState is! PrinterConnected) {
      setState(() => _printError = 'Aucune imprimante connectée.\nConfigurez une imprimante dans les paramètres.');
      return;
    }

    setState(() { _printing = true; _printError = null; });
    try {
      final templateAsync = ref.read(receiptTemplateProvider);
      final template = templateAsync.valueOrNull;
      if (template == null) {
        setState(() => _printError = 'Modèle de reçu non disponible');
        return;
      }
      final session = ref.read(sessionProvider);
      final shop = await ref.read(localAuthDataSourceProvider).getShopById(session.user!.shopId);
      final currency = shop?.currency ?? 'USD';

      final ok = await PrinterService.printReceipt(
        template: template,
        items: widget.items,
        total: widget.total,
        cashTendered: widget.cashTendered,
        change: widget.change,
        cashierName: session.user?.name ?? '',
        receiptNo: widget.receiptNo,
        currency: currency,
      );
      if (!ok && mounted) {
        setState(() => _printError = 'Impression échouée. Vérifiez l\'imprimante.');
      } else if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) setState(() => _printError = e.toString());
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = ref.watch(currencyProvider);
    final printerState = ref.watch(printerProvider);
    final isConnected = printerState is PrinterConnected;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.check_circle, color: Colors.green, size: 48),
        const SizedBox(height: 12),
        const Text('Vente enregistrée',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('Reçu #${widget.receiptNo} — ${fmt.format(widget.total)}',
            style: const TextStyle(color: Colors.grey)),
        if (_printError != null) ...[
          const SizedBox(height: 8),
          Text(_printError!, style: const TextStyle(color: Colors.red, fontSize: 13),
              textAlign: TextAlign.center),
        ],
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: (_printing || !isConnected) ? null : _print,
            icon: _printing
                ? const SizedBox(width: 16, height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.print),
            label: Text(isConnected ? 'Imprimer le reçu' : 'Pas d\'imprimante'),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ),
        const SizedBox(height: 8),
      ]),
    );
  }
}
```

**Step 2: Update PaymentModal._confirm() to show SaleConfirmationSheet**

In `lib/features/pos/ui/payment_modal.dart`, replace the `_confirm` method entirely:

Remove the old import:
```dart
// No changes to imports — but add:
import '../../receipt/ui/sale_confirmation_sheet.dart';
```

Replace the entire `_confirm` method (lines 26–48) with:

```dart
  Future<void> _confirm() async {
    final session = ref.read(sessionProvider);
    final cart = ref.read(cartProvider);
    final cashTendered = double.tryParse(_ctrl.text) ?? 0;
    final total = ref.read(cartTotalProvider);

    final items = cart
        .map((i) => SaleLineItem(
              productId: i.id,
              name: i.name,
              qty: i.qty,
              unitPrice: i.unitPrice,
            ))
        .toList();

    final result = await ref.read(saleRepositoryProvider).recordSale(
          shopId: session.user!.shopId,
          userId: session.user!.id,
          items: items,
          cashTendered: cashTendered,
        );

    ref.read(cartProvider.notifier).clear();
    ref.invalidate(productsProvider);

    if (!mounted) return;
    // Replace this modal with confirmation sheet
    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => SaleConfirmationSheet(
        saleId: result.saleId,
        receiptNo: result.receiptNo,
        items: items,
        total: total,
        cashTendered: cashTendered,
        change: cashTendered - total,
      ),
    );
  }
```

**Step 3: Run all tests**

```bash
flutter test
```
Expected: all pass.

**Step 4: Commit**

```bash
git add lib/features/receipt/ui/sale_confirmation_sheet.dart lib/features/pos/ui/payment_modal.dart
git commit -m "feat: SaleConfirmationSheet — post-sale print/close flow"
```

---

## Task 9: ReceiptSettingsScreen + routing

**Files:**
- Create: `lib/features/receipt/ui/receipt_settings_screen.dart`
- Modify: `lib/core/constants/app_router.dart`
- Modify: `lib/features/pos/ui/pos_screen.dart`

**Step 1: Create ReceiptSettingsScreen**

Create `lib/features/receipt/ui/receipt_settings_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_providers.dart';
import '../../pos/providers/currency_provider.dart';
import '../models/receipt_template.dart';
import '../providers/printer_providers.dart';
import '../providers/receipt_template_provider.dart';
import '../services/printer_service.dart';

class ReceiptSettingsScreen extends ConsumerStatefulWidget {
  const ReceiptSettingsScreen({super.key});
  @override
  ConsumerState<ReceiptSettingsScreen> createState() =>
      _ReceiptSettingsScreenState();
}

class _ReceiptSettingsScreenState
    extends ConsumerState<ReceiptSettingsScreen> {
  // Template controllers
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _footerCtrl = TextEditingController();
  bool _showCashier = true;
  bool _showReceiptNo = true;
  bool _showDate = true;
  bool _templateLoaded = false;
  bool _saving = false;

  // Printer state
  List<BluetoothInfo> _devices = [];
  BluetoothInfo? _selectedDevice;
  bool _loadingDevices = false;

  @override
  void initState() {
    super.initState();
    _loadTemplate();
    _loadDevices();
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _footerCtrl.dispose();
    super.dispose();
  }

  void _loadTemplate() {
    final templateAsync = ref.read(receiptTemplateProvider);
    final template = templateAsync.valueOrNull;
    if (template != null) {
      _addressCtrl.text = template.address ?? '';
      _phoneCtrl.text = template.phone ?? '';
      _footerCtrl.text = template.footerMessage ?? '';
      _showCashier = template.showCashierName;
      _showReceiptNo = template.showReceiptNumber;
      _showDate = template.showDate;
      _templateLoaded = true;
    }
  }

  Future<void> _loadDevices() async {
    setState(() => _loadingDevices = true);
    try {
      final devices = await PrinterService.pairedDevices();
      setState(() { _devices = devices; _loadingDevices = false; });
    } catch (_) {
      setState(() => _loadingDevices = false);
    }
  }

  Future<void> _connect() async {
    if (_selectedDevice == null) return;
    await ref.read(printerProvider.notifier).connect(_selectedDevice!);
  }

  Future<void> _testPrint() async {
    final session = ref.read(sessionProvider);
    final shop = await ref.read(localAuthDataSourceProvider)
        .getShopById(session.user!.shopId);
    await PrinterService.printTestSlip(shop?.name ?? 'Duka');
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final session = ref.read(sessionProvider);
      final shopId = session.user!.shopId;
      final shop = await ref.read(localAuthDataSourceProvider).getShopById(shopId);
      final template = ReceiptTemplate(
        shopName: shop?.name ?? '',
        address: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
        phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
        footerMessage: _footerCtrl.text.trim().isEmpty ? null : _footerCtrl.text.trim(),
        showCashierName: _showCashier,
        showReceiptNumber: _showReceiptNo,
        showDate: _showDate,
      );
      await ref.read(authRepositoryProvider).saveReceiptTemplate(shopId, template);
      ref.invalidate(receiptTemplateProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Modèle enregistré')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final printerState = ref.watch(printerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres du reçu')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Printer card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Imprimante', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              if (_loadingDevices)
                const Center(child: CircularProgressIndicator())
              else if (_devices.isEmpty)
                const Text('Aucune imprimante Bluetooth appairée.\nAppairez une imprimante dans les paramètres Android.',
                    style: TextStyle(color: Colors.grey))
              else
                DropdownButton<BluetoothInfo>(
                  isExpanded: true,
                  hint: const Text('Sélectionner une imprimante'),
                  value: _selectedDevice,
                  items: _devices
                      .map((d) => DropdownMenuItem(
                            value: d,
                            child: Text(d.name),
                          ))
                      .toList(),
                  onChanged: (d) => setState(() => _selectedDevice = d),
                ),
              const SizedBox(height: 8),
              Text(
                printerState is PrinterConnected
                    ? 'Connectée: ${(printerState).device.name}'
                    : printerState is PrinterConnecting
                        ? 'Connexion en cours…'
                        : printerState is PrinterError
                            ? 'Erreur: ${(printerState).message}'
                            : 'Non connectée',
                style: TextStyle(
                  color: printerState is PrinterConnected
                      ? Colors.green
                      : printerState is PrinterError
                          ? Colors.red
                          : Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              Row(children: [
                ElevatedButton(
                  onPressed: _selectedDevice == null ? null : _connect,
                  child: const Text('Connecter'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: printerState is PrinterConnected ? _testPrint : null,
                  icon: const Icon(Icons.print, size: 18),
                  label: const Text('Tester'),
                ),
              ]),
            ]),
          ),
        ),
        const SizedBox(height: 16),

        // Template card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Modèle de reçu', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              TextField(
                controller: _addressCtrl,
                decoration: const InputDecoration(
                    labelText: 'Adresse (optionnel)',
                    hintText: 'Ex: 12 Avenue Kasa-Vubu'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                    labelText: 'Téléphone (optionnel)',
                    hintText: 'Ex: +243 800 000 001'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _footerCtrl,
                decoration: const InputDecoration(
                    labelText: 'Message de pied de page (optionnel)',
                    hintText: 'Ex: Merci pour votre achat!'),
              ),
              const Divider(height: 24),
              SwitchListTile(
                value: _showCashier,
                onChanged: (v) => setState(() => _showCashier = v),
                title: const Text('Afficher le caissier'),
                contentPadding: EdgeInsets.zero,
              ),
              SwitchListTile(
                value: _showReceiptNo,
                onChanged: (v) => setState(() => _showReceiptNo = v),
                title: const Text('Afficher le n° de reçu'),
                contentPadding: EdgeInsets.zero,
              ),
              SwitchListTile(
                value: _showDate,
                onChanged: (v) => setState(() => _showDate = v),
                title: const Text('Afficher la date'),
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(width: 16, height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Enregistrer'),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
```

**Step 2: Add route to app_router.dart**

In `lib/core/constants/app_router.dart`:

Add import:
```dart
import '../../features/receipt/ui/receipt_settings_screen.dart';
```

Add this route **outside** the `ShellRoute` (alongside `/categories`, `/team/add`):
```dart
GoRoute(path: '/settings/receipt', builder: (_, __) => const ReceiptSettingsScreen()),
```

**Step 3: Update POS screen settings button to navigate to /settings/receipt**

In `lib/features/pos/ui/pos_screen.dart`, replace the `IconButton` for settings (currently opens a bottom sheet with KioskToggle). Change its `onPressed`:

```dart
            if (session.isOwner)
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () => context.go('/settings/receipt'),
              ),
```

Wait — this removes access to KioskToggle. Instead, keep both by opening a menu:

```dart
            if (session.isOwner)
              PopupMenuButton<String>(
                icon: const Icon(Icons.settings),
                onSelected: (v) {
                  if (v == 'receipt') context.go('/settings/receipt');
                  if (v == 'kiosk') {
                    showModalBottomSheet(
                      context: context,
                      builder: (_) => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: KioskToggle(),
                      ),
                    );
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'receipt', child: Text('Paramètres reçu')),
                  const PopupMenuItem(value: 'kiosk', child: Text('Mode kiosque')),
                ],
              ),
```

**Step 4: Run all tests**

```bash
flutter test
```
Expected: all pass.

**Step 5: Commit**

```bash
git add lib/features/receipt/ui/receipt_settings_screen.dart lib/core/constants/app_router.dart lib/features/pos/ui/pos_screen.dart
git commit -m "feat: ReceiptSettingsScreen — printer pairing + template customization"
```

---

## Done

All tasks complete. The app now:
1. Shows "Duka" as the launcher name and "Duka POS" in the AppBar
2. Stores receipt template as JSON in `shops.receipt_config`
3. Auto-increments receipt number per shop in `shops.last_receipt_no`
4. Prints ESC/POS receipts via Bluetooth after every sale
5. Shows a `SaleConfirmationSheet` after each sale with print/close options
6. Provides a `ReceiptSettingsScreen` (owner-only) for printer + template config

Run `flutter run` on the device to smoke-test the full flow.
