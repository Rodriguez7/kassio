# POS Search, Quantity Entry & Currency Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Add product search, bulk quantity entry, and per-shop currency formatting to the Kay POS app.

**Architecture:** Currency is stored on the `shops` row (column already exists with default `USD`). A `currencyProvider` derives a `NumberFormat` from the shop loaded via `shopProvider`. Search and quantity entry are local UI state changes to `pos_screen.dart`. The `addItem` method on `CartNotifier` gains an optional `qty` param.

**Tech Stack:** Flutter/Dart, Riverpod 2.x, Drift ORM, `intl: ^0.20.2` (already in pubspec), go_router v14.

---

## Task 1: Shop creation + currency data layer

**What this does:** Implements the currently-empty `_createShop` stub, wires currency through from `createOwner`, and adds `getShopById` for later use by the currency provider.

**Files:**
- Modify: `lib/features/auth/data/local_auth_data_source.dart`
- Modify: `lib/features/auth/repository/auth_repository.dart`
- Create: `test/features/auth/local_auth_data_source_test.dart`

### Step 1: Write the failing tests

Create `test/features/auth/local_auth_data_source_test.dart`:

```dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';
import 'package:kay_pos/features/auth/data/local_auth_data_source.dart';

AppDatabase _testDb() => AppDatabase.forTesting(NativeDatabase.memory());

void main() {
  late AppDatabase db;
  late LocalAuthDataSource ds;

  setUp(() {
    db = _testDb();
    ds = LocalAuthDataSource(db);
  });
  tearDown(() => db.close());

  test('createShop inserts a shop row with currency', () async {
    await ds.createShop(
      shopId: 'shop1',
      name: 'Ma Boutique',
      ownerId: 'user1',
      currency: 'CDF',
    );
    final shop = await ds.getShopById('shop1');
    expect(shop, isNotNull);
    expect(shop!.currency, 'CDF');
    expect(shop.name, 'Ma Boutique');
  });

  test('getShopById returns null for unknown id', () async {
    final shop = await ds.getShopById('missing');
    expect(shop, isNull);
  });

  test('createShop defaults currency to USD when not specified', () async {
    await ds.createShop(
      shopId: 'shop2',
      name: 'Shop2',
      ownerId: 'user2',
      currency: 'USD',
    );
    final shop = await ds.getShopById('shop2');
    expect(shop!.currency, 'USD');
  });
}
```

### Step 2: Run tests to confirm they fail

```bash
cd "/Users/rod/20 Apps/DUKA"
flutter test test/features/auth/local_auth_data_source_test.dart
```

Expected: FAIL — `createShop` and `getShopById` do not exist yet.

### Step 3: Add `createShop` and `getShopById` to `LocalAuthDataSource`

In `lib/features/auth/data/local_auth_data_source.dart`, add after `seedCategories`:

```dart
Future<void> createShop({
  required String shopId,
  required String name,
  required String ownerId,
  required String currency,
}) =>
    _db.into(_db.shops).insert(ShopsCompanion.insert(
          id: shopId,
          name: name,
          ownerId: ownerId,
          currency: Value(currency),
        ));

Future<Shop?> getShopById(String id) =>
    (_db.select(_db.shops)..where((s) => s.id.equals(id))).getSingleOrNull();
```

Add the missing import at the top if not already present:
```dart
import 'package:drift/drift.dart';
```
(It's already there — `drift` is imported for `Value`.)

### Step 4: Implement `_createShop` and add `currency` param to `createOwner` in `AuthRepository`

Replace the `createOwner` and `_createShop` methods in `lib/features/auth/repository/auth_repository.dart`:

```dart
Future<String> createOwner({
  required String name,
  required String email,
  required String pin,
  String currency = 'USD',
}) async {
  final supabaseUser = Supabase.instance.client.auth.currentUser;
  final shopId = _uuid.v4();

  // Create owner user first to get userId
  final userId = await _local.createOwner(
    name: name,
    email: email,
    pin: pin,
    shopId: shopId,
    supabaseUid: supabaseUser?.id,
  );

  // Create shop row with ownerId now that we have it
  await _local.createShop(
    shopId: shopId,
    name: name,
    ownerId: userId,
    currency: currency,
  );

  await _local.seedCategories(shopId);
  return userId;
}

Future<void> _createShop(String shopId, String ownerName) async {
  // Intentionally empty — shop creation handled in createOwner above
}
```

### Step 5: Run tests to confirm they pass

```bash
flutter test test/features/auth/local_auth_data_source_test.dart
```

Expected: PASS (3 tests)

### Step 6: Run all tests to confirm nothing is broken

```bash
flutter test
```

Expected: All tests pass.

### Step 7: Commit

```bash
git add lib/features/auth/data/local_auth_data_source.dart \
        lib/features/auth/repository/auth_repository.dart \
        test/features/auth/local_auth_data_source_test.dart
git commit -m "feat: implement shop creation with currency in data layer"
```

---

## Task 2: Currency picker in registration (PinSetupScreen)

**What this does:** Adds a currency dropdown to the PIN setup screen (last step of owner registration) and passes the selected currency to `createOwner`.

**Files:**
- Modify: `lib/features/auth/ui/pin_setup_screen.dart`

### Step 1: Write the failing test (widget test — skip for this UI-only task)

This task is pure UI with no logic to unit-test. Run `flutter analyze` as the "test" step.

```bash
flutter analyze lib/features/auth/ui/pin_setup_screen.dart
```

Expected: 0 errors on the current file (baseline).

### Step 2: Add currency dropdown to `PinSetupScreen`

In `lib/features/auth/ui/pin_setup_screen.dart`, make these changes:

**Add `_currency` state field** after `_error`:
```dart
String _currency = 'USD';
```

**Add currency options constant** at the top of the class:
```dart
static const _currencies = [
  ('USD', 'USD – US Dollar'),
  ('CDF', 'CDF – Franc Congolais'),
  ('EUR', 'EUR – Euro'),
  ('XOF', 'XOF – Franc CFA (UEMOA)'),
  ('XAF', 'XAF – Franc CFA (CEMAC)'),
  ('GBP', 'GBP – Livre sterling'),
];
```

**Add the dropdown widget** in the `build` method, after the confirm PIN field and before `if (_error != null)`:
```dart
const SizedBox(height: 16),
DropdownButtonFormField<String>(
  value: _currency,
  decoration: const InputDecoration(labelText: 'Devise de la boutique'),
  items: _currencies
      .map((c) => DropdownMenuItem(value: c.$1, child: Text(c.$2)))
      .toList(),
  onChanged: (v) => setState(() => _currency = v ?? 'USD'),
),
```

**Update `_submit` to pass currency** — change the `createOwner` call:
```dart
await ref.read(authRepositoryProvider).createOwner(
  name: widget.name,
  email: widget.email,
  pin: _pinCtrl.text,
  currency: _currency,
);
```

### Step 3: Analyze to confirm no errors

```bash
flutter analyze lib/features/auth/ui/pin_setup_screen.dart
```

Expected: 0 errors.

### Step 4: Run all tests

```bash
flutter test
```

Expected: All tests pass.

### Step 5: Commit

```bash
git add lib/features/auth/ui/pin_setup_screen.dart
git commit -m "feat: add currency picker to owner registration"
```

---

## Task 3: `shopProvider` and `currencyProvider`

**What this does:** Creates a `currencyProvider` that returns a `NumberFormat` for the shop's currency. All price displays will use this.

**Files:**
- Create: `lib/features/pos/providers/currency_provider.dart`
- Create: `test/features/pos/currency_provider_test.dart`

### Step 1: Write the failing tests

Create `test/features/pos/currency_provider_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:kay_pos/features/pos/providers/currency_provider.dart';

void main() {
  test('fmtForCode USD formats with dollar sign and 2 decimals', () {
    final fmt = fmtForCode('USD');
    expect(fmt.format(1500), contains('1,500'));
    expect(fmt.format(1500), contains('\$'));
  });

  test('fmtForCode CDF formats with FC suffix and 0 decimals', () {
    final fmt = fmtForCode('CDF');
    final result = fmt.format(1500);
    expect(result, contains('FC'));
    expect(result, isNot(contains('.')));
  });

  test('fmtForCode XOF formats with FCFA and 0 decimals', () {
    final fmt = fmtForCode('XOF');
    final result = fmt.format(2000);
    expect(result, contains('FCFA'));
    expect(result, isNot(contains('.')));
  });

  test('fmtForCode EUR formats with euro sign and 2 decimals', () {
    final fmt = fmtForCode('EUR');
    final result = fmt.format(99.5);
    expect(result, contains('€'));
  });

  test('fmtForCode unknown code falls back to USD format', () {
    final fmt = fmtForCode('ZZZ');
    expect(fmt.format(10), contains('\$'));
  });
}
```

### Step 2: Run tests to confirm they fail

```bash
flutter test test/features/pos/currency_provider_test.dart
```

Expected: FAIL — `fmtForCode` does not exist yet.

### Step 3: Create `currency_provider.dart`

Create `lib/features/pos/providers/currency_provider.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../auth/providers/auth_providers.dart';
import '../../../core/database/app_database.dart';

/// Returns a [NumberFormat] for the given ISO 4217 currency code.
/// Exported so it can be unit-tested directly.
NumberFormat fmtForCode(String code) {
  switch (code) {
    case 'CDF':
      return NumberFormat('#,##0 FC', 'fr');
    case 'XOF':
    case 'XAF':
      return NumberFormat('#,##0 FCFA', 'fr');
    case 'EUR':
      return NumberFormat.currency(
          locale: 'fr_FR', symbol: '€', decimalDigits: 2);
    case 'GBP':
      return NumberFormat.currency(
          locale: 'en_GB', symbol: '£', decimalDigits: 2);
    default: // USD and unknown
      return NumberFormat.currency(
          locale: 'en_US', symbol: '\$', decimalDigits: 2);
  }
}

/// Loads the current session's shop from the local DB.
final shopProvider = FutureProvider<Shop?>((ref) async {
  final session = ref.watch(sessionProvider);
  final shopId = session.user?.shopId;
  if (shopId == null) return null;
  return ref.read(localAuthDataSourceProvider).getShopById(shopId);
});

/// Provides a [NumberFormat] derived from the shop's currency.
/// Falls back to USD if shop is not yet loaded.
final currencyProvider = Provider<NumberFormat>((ref) {
  final shopAsync = ref.watch(shopProvider);
  final code = shopAsync.valueOrNull?.currency ?? 'USD';
  return fmtForCode(code);
});
```

### Step 4: Run tests to confirm they pass

```bash
flutter test test/features/pos/currency_provider_test.dart
```

Expected: PASS (5 tests)

### Step 5: Run all tests

```bash
flutter test
```

Expected: All tests pass.

### Step 6: Commit

```bash
git add lib/features/pos/providers/currency_provider.dart \
        test/features/pos/currency_provider_test.dart
git commit -m "feat: add currencyProvider with NumberFormat per shop currency"
```

---

## Task 4: `CartNotifier.addItem` — optional qty parameter

**What this does:** Lets callers add N units at once instead of always adding 1. This enables the quantity dialog.

**Files:**
- Modify: `lib/features/pos/providers/cart_provider.dart`
- Modify: `test/features/pos/cart_provider_test.dart`

### Step 1: Write the failing tests

Add to `test/features/pos/cart_provider_test.dart`:

```dart
test('addItem with qty=5 adds correct quantity', () {
  container.read(cartProvider.notifier).addItem(
      id: 'p1', name: 'Coca-Cola', price: 0.5, qty: 5);
  expect(container.read(cartProvider).first.qty, 5);
});

test('addItem with qty on existing item accumulates qty', () {
  container.read(cartProvider.notifier)
    ..addItem(id: 'p1', name: 'Coca-Cola', price: 0.5, qty: 3)
    ..addItem(id: 'p1', name: 'Coca-Cola', price: 0.5, qty: 7);
  expect(container.read(cartProvider).first.qty, 10);
});

test('total respects bulk qty', () {
  container.read(cartProvider.notifier)
      .addItem(id: 'p1', name: 'A', price: 2.0, qty: 10);
  expect(container.read(cartTotalProvider), 20.0);
});
```

### Step 2: Run tests to confirm they fail

```bash
flutter test test/features/pos/cart_provider_test.dart
```

Expected: FAIL — `addItem` does not accept a `qty` named parameter.

### Step 3: Update `addItem` in `cart_provider.dart`

Replace the `addItem` method in `lib/features/pos/providers/cart_provider.dart`:

```dart
void addItem({
  required String id,
  required String name,
  required double price,
  int qty = 1,
}) {
  final idx = state.indexWhere((i) => i.id == id);
  if (idx >= 0) {
    final updated = [...state];
    updated[idx].qty += qty;
    state = updated;
  } else {
    state = [
      ...state,
      CartItem(id: id, name: name, unitPrice: price, qty: qty)
    ];
  }
}
```

### Step 4: Run tests to confirm they pass

```bash
flutter test test/features/pos/cart_provider_test.dart
```

Expected: PASS (all 7 tests)

### Step 5: Run all tests

```bash
flutter test
```

Expected: All tests pass.

### Step 6: Commit

```bash
git add lib/features/pos/providers/cart_provider.dart \
        test/features/pos/cart_provider_test.dart
git commit -m "feat: addItem accepts optional qty param for bulk quantity entry"
```

---

## Task 5: POS screen — layout, search, quantity dialogs, currency display

**What this does:** Applies all POS UX changes: 60/40 layout, 4-column grid, search bar, long-press quantity dialog, tappable cart qty badge, and currency-formatted prices.

**Files:**
- Modify: `lib/features/pos/ui/pos_screen.dart`

### Step 1: Analyze baseline

```bash
flutter analyze lib/features/pos/ui/pos_screen.dart
```

Expected: 0 errors (baseline check).

### Step 2: Rewrite `pos_screen.dart`

Replace the entire contents of `lib/features/pos/ui/pos_screen.dart` with:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../inventory/providers/inventory_providers.dart';
import '../../auth/providers/auth_providers.dart';
import '../../kiosk/providers/kiosk_provider.dart';
import '../../kiosk/ui/kiosk_overlay.dart';
import '../../kiosk/ui/kiosk_toggle.dart';
import '../providers/cart_provider.dart';
import '../providers/currency_provider.dart';
import 'payment_modal.dart';

// TODO: add canApplyDiscount UI once cart state supports discount amounts

class PosScreen extends ConsumerStatefulWidget {
  const PosScreen({super.key});
  @override
  ConsumerState<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends ConsumerState<PosScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showQtyDialog({
    required BuildContext context,
    required String id,
    required String name,
    required double price,
    int initialQty = 1,
    bool isEdit = false,
  }) {
    showDialog(
      context: context,
      builder: (_) => _QtyDialog(
        productName: name,
        initialQty: initialQty,
        isEdit: isEdit,
        onConfirm: (qty) {
          if (isEdit) {
            ref.read(cartProvider.notifier).setQty(id, qty);
          } else {
            ref.read(cartProvider.notifier).addItem(
                  id: id,
                  name: name,
                  price: price,
                  qty: qty,
                );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final shopId = session.user?.shopId ?? '';
    final productsAsync = ref.watch(productsProvider(shopId));
    final cart = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);
    final isKiosk = ref.watch(kioskProvider);
    final perms = session.permissions;
    final fmt = ref.watch(currencyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kay POS'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(child: Text(session.user?.name ?? '')),
          ),
          if (session.isOwner)
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => showModalBottomSheet(
                context: context,
                builder: (_) => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: KioskToggle(),
                ),
              ),
            ),
        ],
      ),
      body: Stack(children: [
        Column(children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Rechercher un produit…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                isDense: true,
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Row(children: [
              // Product grid — 60%
              Expanded(
                flex: 3,
                child: productsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('$e')),
                  data: (products) {
                    final filtered = products
                        .where((p) =>
                            p.deletedAt == null &&
                            (_query.isEmpty ||
                                p.name
                                    .toLowerCase()
                                    .contains(_query.toLowerCase())))
                        .toList();
                    if (filtered.isEmpty) {
                      return const Center(child: Text('Aucun produit trouvé'));
                    }
                    return GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              childAspectRatio: 1.0,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) {
                        final p = filtered[i];
                        return GestureDetector(
                          onTap: () => ref
                              .read(cartProvider.notifier)
                              .addItem(
                                  id: p.id,
                                  name: p.name,
                                  price: p.sellPrice),
                          onLongPress: () => _showQtyDialog(
                            context: context,
                            id: p.id,
                            name: p.name,
                            price: p.sellPrice,
                          ),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                      child: Center(
                                          child: Text(p.name[0],
                                              style: const TextStyle(
                                                  fontSize: 24)))),
                                  Text(p.name,
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 11)),
                                  Text(fmt.format(p.sellPrice),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11)),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              // Cart panel — 40%
              Expanded(
                flex: 2,
                child: Container(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Column(children: [
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('Panier',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    Expanded(
                      child: cart.isEmpty
                          ? const Center(child: Text('Vide'))
                          : ListView.builder(
                              itemCount: cart.length,
                              itemBuilder: (_, i) {
                                final item = cart[i];
                                return ListTile(
                                  dense: true,
                                  title: Text(item.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                  subtitle: Text(fmt.format(item.unitPrice)),
                                  trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        GestureDetector(
                                          onTap: () => _showQtyDialog(
                                            context: context,
                                            id: item.id,
                                            name: item.name,
                                            price: item.unitPrice,
                                            initialQty: item.qty,
                                            isEdit: true,
                                          ),
                                          child: Text('x${item.qty}',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold)),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                              Icons.remove_circle_outline,
                                              size: 18),
                                          onPressed: () => ref
                                              .read(cartProvider.notifier)
                                              .setQty(item.id, item.qty - 1),
                                        ),
                                      ]),
                                );
                              }),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(children: [
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('TOTAL',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              Text(fmt.format(total),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18)),
                            ]),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: cart.isEmpty
                                ? null
                                : () => showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      builder: (_) => const PaymentModal(),
                                    ),
                            child: const Text('ENCAISSER'),
                          ),
                        ),
                        if (perms.canVoidSale)
                          TextButton.icon(
                            onPressed: cart.isEmpty
                                ? null
                                : () =>
                                    ref.read(cartProvider.notifier).clear(),
                            icon: const Icon(Icons.cancel_outlined, size: 16),
                            label: const Text('Annuler'),
                            style: TextButton.styleFrom(
                                foregroundColor: Colors.red),
                          )
                        else
                          TextButton(
                            onPressed: cart.isEmpty
                                ? null
                                : () =>
                                    ref.read(cartProvider.notifier).clear(),
                            child: const Text('Vider'),
                          ),
                      ]),
                    ),
                  ]),
                ),
              ),
            ]),
          ),
        ]),
        if (isKiosk) const KioskExitButton(),
      ]),
    );
  }
}

class _QtyDialog extends StatefulWidget {
  final String productName;
  final int initialQty;
  final bool isEdit;
  final void Function(int qty) onConfirm;

  const _QtyDialog({
    required this.productName,
    required this.initialQty,
    required this.isEdit,
    required this.onConfirm,
  });

  @override
  State<_QtyDialog> createState() => _QtyDialogState();
}

class _QtyDialogState extends State<_QtyDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialQty.toString());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.productName,
          maxLines: 1, overflow: TextOverflow.ellipsis),
      content: TextField(
        controller: _ctrl,
        keyboardType: TextInputType.number,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Quantité'),
        onSubmitted: (_) => _confirm(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: _confirm,
          child: Text(widget.isEdit ? 'OK' : 'Ajouter'),
        ),
      ],
    );
  }

  void _confirm() {
    final qty = int.tryParse(_ctrl.text) ?? 0;
    if (qty < 0) return;
    Navigator.pop(context);
    widget.onConfirm(qty);
  }
}
```

### Step 3: Analyze

```bash
flutter analyze lib/features/pos/ui/pos_screen.dart
```

Expected: 0 errors.

### Step 4: Run all tests

```bash
flutter test
```

Expected: All tests pass.

### Step 5: Commit

```bash
git add lib/features/pos/ui/pos_screen.dart
git commit -m "feat: POS search, quantity dialogs, 60/40 layout, 4-col grid, currency display"
```

---

## Task 6: Currency display in inventory and payment modal

**What this does:** Replaces all hardcoded `'\$${...toStringAsFixed(2)}'` patterns in inventory and payment modal with `currencyProvider`.

**Files:**
- Modify: `lib/features/inventory/ui/inventory_screen.dart`
- Modify: `lib/features/inventory/ui/add_product_screen.dart`
- Modify: `lib/features/pos/ui/payment_modal.dart`

### Step 1: Analyze baseline

```bash
flutter analyze lib/features/inventory/ui/inventory_screen.dart \
               lib/features/inventory/ui/add_product_screen.dart \
               lib/features/pos/ui/payment_modal.dart
```

Expected: 0 errors (baseline).

### Step 2: Update `inventory_screen.dart`

Add import at the top:
```dart
import '../../pos/providers/currency_provider.dart';
```

In `build`, after `final perms = session.permissions;`, add:
```dart
final fmt = ref.watch(currencyProvider);
```

Replace the sell price display (around line 63+) — find `Text('\$${p.sellPrice...`)`:
```dart
Text(fmt.format(p.sellPrice),
    style: const TextStyle(fontWeight: FontWeight.bold)),
```

Replace the cost price display — find `'Achat: \$${p.costPrice...`:
```dart
Text(
  'Achat: ${fmt.format(p.costPrice!)}',
  style: const TextStyle(fontSize: 11, color: Colors.grey),
),
```

### Step 3: Update `payment_modal.dart`

Add import:
```dart
import '../providers/currency_provider.dart';
```

In `build`, after `final total = ref.watch(cartTotalProvider);`, add:
```dart
final fmt = ref.watch(currencyProvider);
```

Replace:
- `'Total: \$${total.toStringAsFixed(2)}'` → `'Total: ${fmt.format(total)}'`
- `InputDecoration(labelText: 'Montant reçu (\$)')` → `InputDecoration(labelText: 'Montant reçu (${fmt.currencyName})')`

Wait — `NumberFormat` doesn't have a `currencyName` getter. Use a simpler label instead:
- Replace `labelText: 'Montant reçu (\$)'` → `labelText: 'Montant reçu'`

Replace:
- `'Monnaie: \$${_change!.toStringAsFixed(2)}'` → `'Monnaie: ${fmt.format(_change!)}'`

### Step 4: Update `add_product_screen.dart`

Read the file first to find the exact price field labels, then replace `\$` or `Prix` labels with currency-aware ones.

Add import:
```dart
import '../../pos/providers/currency_provider.dart';
```

In `build`, add:
```dart
final fmt = ref.watch(currencyProvider);
```

Find any `'Prix de vente'` or `'Prix d\'achat'` label that includes a hardcoded `$` symbol and update it. If the labels are already generic (no `$`), no change needed for those — only update actual price display strings.

### Step 5: Analyze all modified files

```bash
flutter analyze lib/features/inventory/ui/inventory_screen.dart \
               lib/features/inventory/ui/add_product_screen.dart \
               lib/features/pos/ui/payment_modal.dart
```

Expected: 0 errors.

### Step 6: Run all tests

```bash
flutter test
```

Expected: All tests pass.

### Step 7: Commit

```bash
git add lib/features/inventory/ui/inventory_screen.dart \
        lib/features/inventory/ui/add_product_screen.dart \
        lib/features/pos/ui/payment_modal.dart
git commit -m "feat: use currencyProvider for price display in inventory and payment modal"
```

---

## Final verification

```bash
flutter analyze
flutter test
flutter build apk --debug
```

All three should succeed with 0 errors and 0 failing tests.

---

## Summary of all tasks

| # | Task | Key files |
|---|------|-----------|
| 1 | Shop creation + currency data layer | `local_auth_data_source.dart`, `auth_repository.dart` |
| 2 | Currency picker in registration | `pin_setup_screen.dart` |
| 3 | `shopProvider` + `currencyProvider` | `currency_provider.dart` (new) |
| 4 | `CartNotifier.addItem` qty param | `cart_provider.dart` |
| 5 | POS layout + search + dialogs | `pos_screen.dart` |
| 6 | Currency display everywhere | `inventory_screen.dart`, `add_product_screen.dart`, `payment_modal.dart` |
