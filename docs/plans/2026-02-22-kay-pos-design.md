# Kay POS — MVP Design Document

**Date:** 2026-02-22
**Version:** 1.0
**Status:** Approved
**Scope:** MVP v1.0 — PIN auth, cash POS, product catalog, stock tracking, daily summary, kiosk mode, offline-first

---

## 1. Architecture

**Pattern:** Feature-first + Riverpod + Repository

Code is organized by feature. Each feature owns its data sources, repository, Riverpod providers, and UI. The repository pattern abstracts whether data comes from local SQLite or Supabase — features never touch the database or network directly.

**State management:** Riverpod — handles async state, offline queue, role-based UI scoping, and kiosk mode cleanly without boilerplate overhead.

---

## 2. Project Structure

```
lib/
├── main.dart
├── app.dart                    # MaterialApp, router, theme
├── core/
│   ├── database/               # SQLite + SQLCipher setup, migrations (Drift)
│   ├── sync/                   # Offline sync queue, connectivity watcher
│   ├── security/               # PIN hashing (argon2id), session management
│   └── constants/              # App-wide enums, strings, config
├── features/
│   ├── auth/
│   │   ├── data/               # SupabaseAuthDataSource, LocalPinDataSource
│   │   ├── repository/         # AuthRepository
│   │   ├── providers/          # Riverpod providers
│   │   └── ui/                 # LoginScreen, PinSetupScreen, UserSelectScreen
│   ├── pos/
│   │   ├── data/
│   │   ├── repository/
│   │   ├── providers/
│   │   └── ui/                 # PosScreen, CartWidget, PaymentModal
│   ├── inventory/
│   │   ├── data/
│   │   ├── repository/
│   │   ├── providers/
│   │   └── ui/                 # ProductGridScreen, AddProductScreen, StockAdjustSheet
│   ├── reports/
│   │   ├── data/
│   │   ├── repository/
│   │   ├── providers/
│   │   └── ui/                 # DailySummaryScreen
│   └── kiosk/
│       ├── providers/          # KioskProvider (persisted state)
│       └── ui/                 # KioskOverlay, PinExitSheet
├── shared/
│   ├── widgets/                # Reusable UI components
│   └── models/                 # Shared data models (Product, Sale, User)
└── l10n/
    ├── app_fr.arb              # French — fully populated (MVP)
    ├── app_ln.arb              # Lingala — stubbed, ready for translation
    └── app_sw.arb              # Swahili — stubbed, ready for translation
```

---

## 3. Localization

**MVP language:** French (complete)
**Planned:** Lingala (v1.1), Swahili (v1.2 / East Africa expansion)

All user-facing strings go through `AppLocalizations.of(context).key` — no hardcoded strings in UI code. French `.arb` fully populated at launch. Lingala and Swahili `.arb` files stubbed with identical keys, empty values — adding a language is a translation-only task, zero code changes required.

Language selector added to owner settings in v1.1.

---

## 4. Data Layer

**Packages:** `drift` (type-safe SQLite ORM, code generation) + `sqlcipher_flutter_libs` (encryption at rest)

### MVP Database Tables

```
shops
  id UUID PK, name, owner_id, currency, exchange_rate, address

users
  id UUID PK, supabase_uid (nullable), phone (nullable), pin_hash,
  shop_id FK, role ENUM(owner|manager|cashier), name, avatar_path

products
  id UUID PK, shop_id FK, name, category, sell_price, cost_price (nullable),
  stock_qty, low_stock_threshold, barcode (nullable), image_path (nullable),
  created_at, updated_at, deleted_at (nullable)

sales
  id UUID PK, shop_id FK, user_id FK, total_amount, payment_method DEFAULT 'cash',
  currency, created_at, voided_at (nullable), void_reason (nullable),
  void_by_user_id (nullable)

sale_items
  id UUID PK, sale_id FK, product_id FK, qty, unit_price, subtotal

stock_adjustments
  id UUID PK, product_id FK, qty_change, reason, user_id FK, created_at

audit_log
  id UUID PK, shop_id FK, user_id FK, action, entity_type, entity_id,
  details JSON, created_at

sync_queue
  id UUID PK, table_name, record_id, operation ENUM(insert|update|delete),
  payload JSON, created_at, synced_at (nullable)
```

**Deferred to v1.1:** `customers`, `credit_payments` (credit tracking)

### Key Decisions

- **Encryption:** DB key derived from `deviceId + ownerPinHash` — unreadable without both
- **UUIDs everywhere:** Client-generated, no auto-increment — safe for offline creation and sync
- **Soft deletes:** `deleted_at` on products, `voided_at` on sales — audit trail always intact
- **Atomic writes:** Stock decrement and sale insert happen in a single SQLite transaction
- **Migrations:** Drift versioned migration system — `schemaVersion` increments per release
- **Repository per feature:** Features call repository methods only, never Drift DAOs directly

### Sync Queue Pattern

Every write appends to `sync_queue`. `core/sync/` runs as a background isolate, watches connectivity, drains the queue in order when online, posts to Supabase. Conflict resolution: last-write-wins by `updated_at`. Sales are append-only — local always wins.

---

## 5. Auth & RBAC

### Owner Registration (one-time)

1. Owner enters phone number
2. Supabase Auth sends OTP via SMS (Africa's Talking provider)
3. Owner enters 6-digit OTP → Supabase validates, returns session + UID
4. Owner creates 4-digit PIN → hashed with argon2id → stored locally + synced to Supabase user metadata
5. Device ID bound to account in Supabase
6. JWT stored in `flutter_secure_storage`, refreshed silently in background

### Daily Login (fully offline)

1. App loads → user selector screen (avatar tiles for all accounts on this device)
2. User taps profile → PIN entry screen
3. PIN compared against local argon2id hash
4. Match → session started, role loaded, UI scoped to role
5. No network required

### Staff Accounts

- Owner adds staff: enters name + creates PIN → local-only account, no SMS required
- Each staff account assigned a role (manager or cashier)
- All accounts on the device appear on the user selector screen

### Role Permissions

| Role | Permissions |
|------|-------------|
| **Owner** | POS, inventory, reports (incl. margins), user management, void transactions, export data, kiosk toggle, settings |
| **Manager** | POS, stock adjustments, daily summary, discounts within limit |
| **Cashier** | POS screen only — no reports, no stock, no voids |

`currentUserProvider` (Riverpod) exposes the active role. Restricted UI sections are not rendered — not just hidden — for unauthorized roles.

### Security

- **Lockout:** 5 failed PINs → locked, requires owner PIN or SMS OTP to unlock
- **Auto-logout:** 5 minutes inactivity → returns to user selector
- **Sensitive screens** (profit, reports): PIN re-entry required even within active session
- **SQLCipher key:** `deviceId + ownerPinHash` — DB unreadable if device extracted

---

## 6. POS Core

### Screen Layout

```
┌─────────────────────────────────────────┐
│  [Shop Name]  [Sync Status]  [User: JP] │
├───────────────────────┬─────────────────┤
│                       │  CART           │
│  PRODUCT GRID         │  ─────────────  │
│  ┌──────┐ ┌──────┐   │  Coca-Cola x2   │
│  │Coca  │ │Beer  │   │  $1.00          │
│  │$0.50 │ │$1.20 │   │  Bread  x1      │
│  └──────┘ └──────┘   │  $0.80          │
│  ┌──────┐ ┌──────┐   │  ─────────────  │
│  │Soap  │ │Water │   │  TOTAL: $2.80   │
│  │$0.30 │ │$0.20 │   │                 │
│  └──────┘ └──────┘   │  [CHARGE]       │
│  [+ Quick Add]       │  [Clear Cart]   │
└───────────────────────┴─────────────────┘
```

### Sale Flow

1. Cashier taps product tile → added to cart (qty increments on repeat tap)
2. Long-press cart item → adjust qty or remove
3. Tap CHARGE → Payment modal
   - Enter cash amount tendered → app shows change due
   - Confirm → sale + sale_items written to SQLite atomically, stock decremented, sync_queue appended
4. Cart clears → ready for next sale

### Quick Add

Floating `+` button → bottom sheet: enter product name + price → saved to `products`, added to cart, appears in grid for future sales.

### Currency

- Owner sets daily CDF/USD exchange rate in settings
- Currency toggle on POS header — cashier selects per transaction
- All amounts stored in USD internally, displayed in selected currency
- Reports show USD (toggle to CDF available)

### Void Transactions (Owner / Manager only)

- Cashier role: void button never rendered
- Void requires selecting reason: Damaged / Customer return / Entry error / Other
- Voided sale: `voided_at`, `void_reason`, `void_by_user_id` set — record never deleted
- Audit log entry written automatically

---

## 7. Inventory Management

### Product Catalog

Each product tile shows name, selling price, current stock, and a warning indicator when stock is at or below the low-stock threshold.

**Add/Edit product fields:**
- Name, category, selling price, cost price (optional)
- Stock quantity, low-stock threshold
- Barcode (scan via camera — ML Kit, offline)
- Image (take via camera)

### Stock Adjustments

Owner/Manager selects product → Adjust Stock → enter qty change (+/-) → select reason (Damaged / Expired / Personal use / Recount / Supplier delivery) → saved to `stock_adjustments` + `audit_log`.

### Low-Stock Alerts

- In-app banner on inventory screen for products below threshold
- Badge on inventory nav icon
- Summary card on daily report
- Optional SMS alert via Africa's Talking (owner-configurable per product)

### Barcode Scanning

Package: `mobile_scanner` (wraps ML Kit, fully offline). Available in:
- POS screen: quick product lookup during sale
- Inventory screen: product lookup during stock intake

---

## 8. Reports — Daily Summary

Owner PIN required to view. Data computed from local SQLite — fully offline, instant.

```
┌──────────────────────────────────────┐
│  TODAY — Sat 22 Feb 2026             │
│                                      │
│  Total Sales          $142.50        │
│  Transactions         34             │
│  Avg. Transaction     $4.19          │
│  Gross Profit         $38.20  *      │
│  * only shown if cost prices entered │
│                                      │
│  Top Products                        │
│  1. Coca-Cola 500ml   $22.00  (44x)  │
│  2. Primus Beer       $18.00  (15x)  │
│  3. Bread             $12.00  (24x)  │
│                                      │
│  ⚠️  3 products low on stock         │
└──────────────────────────────────────┘
```

Export via WhatsApp: one tap sends a formatted text summary.

**Deferred to v1.2:** Weekly/monthly date range, product rankings, employee performance.

---

## 9. Kiosk Mode

### Activation

Owner taps "Lock for Cashier" in settings → Android Lock Task Mode activates (DevicePolicyManager) → Home, Back, Recents, notifications, status bar all disabled → only POS screen visible.

Small lock icon in corner → tap → PIN prompt → only Owner PIN exits kiosk.

Kiosk state persisted to SQLite — survives app restarts.

### Fallback

For devices where Device Owner setup is not feasible: Screen Pinning mode. Back+Recents can technically escape — flagged clearly to owner during setup. Sufficient for most use cases.

### Implementation

- App registered as Device Owner via guided in-app ADB setup (one-time, owner onboarding)
- `KioskProvider` (Riverpod) tracks kiosk state
- POS screen checks kiosk state to hide nav bar and disable back gestures

---

## 10. Key Packages

| Package | Purpose |
|---------|---------|
| `flutter_riverpod` | State management |
| `drift` | Type-safe SQLite ORM |
| `sqlcipher_flutter_libs` | SQLite encryption at rest |
| `supabase_flutter` | Auth (OTP) + background sync |
| `flutter_secure_storage` | JWT storage |
| `mobile_scanner` | Offline barcode scanning (ML Kit) |
| `argon2` | PIN hashing |
| `uuid` | Client-side UUID generation |
| `flutter_dotenv` | Environment variables (.env) |
| `connectivity_plus` | Network state detection for sync |
| `flutter_localizations` | i18n (French MVP, Lingala/Swahili later) |
| `africa_s_talking` | SMS — OTP + low-stock alerts |

---

## 11. MVP Scope Boundary

**In MVP (v1.0):**
- PIN auth (owner OTP registration + offline daily login)
- Cash-only POS
- Product catalog + stock tracking
- Daily summary report
- Kiosk mode
- French language
- Single shop, single device

**Deferred:**
- Mobile money payments → v1.1
- Credit tracking → v1.1
- SMS receipts → v1.1
- Barcode scanning → v1.2
- Multi-currency (CDF/USD) → v1.2
- Historical reports → v1.2
- Supabase cloud sync → v2.0
- Multi-shop → v2.0
- Lingala → v1.1
- Swahili → v1.2

---

*Design approved 2026-02-22. Next step: implementation plan.*
