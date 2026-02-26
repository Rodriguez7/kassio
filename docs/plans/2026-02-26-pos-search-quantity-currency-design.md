# Design: POS Search, Quantity Entry, Currency Support

**Date:** 2026-02-26
**Status:** Approved

---

## 1. Currency

**Goal:** Every price in the app displays in the shop's configured currency.

### Data
- Add `currency TEXT NOT NULL DEFAULT 'USD'` column to the `shops` table (migration v3).
- Supported values: `USD`, `CDF`, `EUR`, `XOF`, `XAF`, `GBP`.
- Existing shops default to `USD`.

### Registration
- `RegisterScreen` (or `PhoneEntryScreen` owner flow) gains a currency picker step after shop name — a simple `DropdownButtonFormField` with the 6 options shown as `"USD – US Dollar"`, `"CDF – Franc Congolais"`, etc.
- `AuthRepository.createOwner` accepts the selected currency and stores it in the shop row.

### Runtime formatting
- `currencyProvider` — a `Provider<NumberFormat>` that reads the shop's currency from the session and returns a `NumberFormat.currency(locale: ..., symbol: ..., decimalDigits: ...)` instance.
  - USD/EUR/GBP: 2 decimal places, standard locale.
  - CDF/XOF/XAF: 0 decimal places (these currencies don't use cents in practice).
- All price strings in POS, cart, inventory, and payment modal use `ref.watch(currencyProvider).format(amount)` instead of `'\$${amount.toStringAsFixed(2)}'`.

---

## 2. POS Layout

**Goal:** Match Square POS proportions for a professional cashier experience.

- **60/40 horizontal split**: product grid `Expanded(flex: 3)`, cart panel `Expanded(flex: 2)` (replaces fixed `width: 200`).
- **4-column product grid**: `crossAxisCount: 4`, `childAspectRatio: 1.0`.

---

## 3. Product Search

**Goal:** Cashier can find any product instantly without scrolling.

- Always-visible `TextField` search bar sits between the AppBar and the product grid.
- Controlled by a `_searchQuery` local `StateProvider<String>` (or plain `useState`-style state in a `ConsumerStatefulWidget`).
- Product list filtered client-side: `products.where((p) => p.name.toLowerCase().contains(query.toLowerCase()))`.
- Clearing the field shows all products.
- No network calls — filtering is purely in-memory.

---

## 4. Quantity Entry

**Goal:** Cashier can enter any quantity without tapping repeatedly.

### Adding from the product grid
- **Tap** on a product card → adds 1 unit (existing behavior, unchanged).
- **Long-press** on a product card → opens `_QtyDialog(productId, productName, initialQty: 1)`.
  - Numeric `TextField` (keyboard: `TextInputType.number`), pre-filled with `1`.
  - "Ajouter" button calls `cartProvider.notifier.addItem(id, name, price, qty: entered)`.

### Editing from the cart
- Cart qty badge (`x50`) becomes a `GestureDetector` with `onTap`.
- Tap → opens `_QtyDialog(itemId, itemName, initialQty: currentQty)`.
  - "OK" calls `cartProvider.notifier.setQty(id, entered)`.
  - Entering `0` removes the item (existing `setQty` behavior).

### CartNotifier change
- `addItem` gains an optional `qty` parameter (default `1`).
- When item already exists in cart and `qty > 1`, set quantity to `existing + qty` (not just `+1`).

### Dialog
- `_QtyDialog` is a private `StatefulWidget` defined in `pos_screen.dart` — no new file needed.

---

## 5. Files Changed

| File | Change |
|------|--------|
| `lib/core/database/tables/tables.dart` | Add `currency` column to Shops |
| `lib/core/database/app_database.dart` | Migration v3, update `seedShopCategories` or new helper |
| `lib/features/auth/providers/auth_providers.dart` | Expose `shopCurrency` from session |
| `lib/features/auth/data/local_auth_data_source.dart` | `createShop` accepts currency |
| `lib/features/auth/repository/auth_repository.dart` | `createOwner` accepts currency |
| `lib/features/auth/ui/phone_entry_screen.dart` | Add currency picker to owner registration |
| `lib/features/pos/providers/currency_provider.dart` | New: `currencyProvider` using `intl` |
| `lib/features/pos/providers/cart_provider.dart` | `addItem` gains optional `qty` param |
| `lib/features/pos/ui/pos_screen.dart` | Layout 60/40, 4-col grid, search bar, long-press, qty tap |
| `lib/features/inventory/ui/add_product_screen.dart` | Use `currencyProvider` for price labels |
| `lib/features/inventory/ui/inventory_screen.dart` | Use `currencyProvider` for price display |
| `lib/features/pos/ui/payment_modal.dart` | Use `currencyProvider` for total display |

---

## 6. Out of Scope

- Multi-currency per shop
- Currency conversion
- Changing currency after registration (owner settings — future)
- Barcode/SKU search (future)
