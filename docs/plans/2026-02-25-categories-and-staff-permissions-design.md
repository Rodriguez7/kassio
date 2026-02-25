# Categories & Staff Permissions — Design Doc
**Date:** 2026-02-25
**Status:** Approved
**Inspired by:** Square POS authorization model

---

## Overview

Two features added to Kay POS v1.1:

1. **Custom Categories** — owners/managers can create, rename, and delete their own product categories instead of using a hardcoded list
2. **Staff Management + Permissions** — owner can add staff (cashier/manager), and override individual permissions per person, following Square POS's role + permission-toggle model

---

## 1. Permission Model

### Roles (unchanged in DB)
Three roles already exist: `owner | manager | cashier`

Roles map to Square's Standard/Enhanced/Full levels and set permission defaults.

### Permission Flags
Six boolean permissions stored as a JSON string in a new `permissions` column on `Users`:

| Permission | Cashier default | Manager default | Owner |
|---|---|---|---|
| `canApplyDiscount` | false | true | always true |
| `canVoidSale` | false | true | always true |
| `canViewCostPrice` | false | true | always true |
| `canManageCategories` | false | true | always true |
| `canViewReports` | false | false | always true |
| `canManageStaff` | false | false | always true |

**Owner permissions are hardcoded and non-editable.**
When creating a cashier or manager, role pre-fills the defaults but every toggle is individually overridable.

### `UserPermissions` Dart class
```dart
class UserPermissions {
  final bool canApplyDiscount;
  final bool canVoidSale;
  final bool canViewCostPrice;
  final bool canManageCategories;
  final bool canViewReports;
  final bool canManageStaff;

  static UserPermissions fromRole(String role) { ... }  // pre-fills defaults
  static UserPermissions fromJson(String json) { ... }
  String toJson() { ... }
  UserPermissions forOwner() => UserPermissions(all: true);  // hardcoded
}
```

Permissions are read from `sessionProvider.permissions` — no extra DB queries at enforcement points.

---

## 2. Categories

### New `Categories` Table
```
id        TEXT PRIMARY KEY
shopId    TEXT NOT NULL
name      TEXT NOT NULL
sortOrder INTEGER DEFAULT 0
```

- Seeded on first run with: General, Boissons, Alimentaire, Cosmétiques, Téléphonie, Hygiène
- Products keep `category` as a plain text column (stores name, not FK) — simple and tolerant of renames
- On category rename: update all matching products in the same transaction
- On category delete: blocked if any active product uses it (show count in error message)

### Category Management UI
Accessible from Inventory screen via a "Catégories" button (visible only if `canManageCategories`).

- List view: category name + product count chip + edit/delete icons
- Add: inline text field + confirm button at bottom of list (Square style)
- Edit: tap name → inline edit in place
- Delete: confirmation dialog showing "X produits utilisent cette catégorie"

---

## 3. Staff Management

### "Équipe" Tab
New bottom nav tab, visible only when `canManageStaff` (owner only by default).

**Staff list screen** (Square-style card list):
- Avatar initial + name + role badge + active/inactive indicator
- FAB to add new staff member
- Tap card → staff detail/edit screen

**Add staff screen:**
1. Name field
2. Role selector: Caissier / Gérant (radio buttons with description)
3. Permission toggles — grouped by category, pre-filled from role, all overridable:
   - **Caisse:** Appliquer remise · Annuler vente
   - **Stock:** Voir prix d'achat · Gérer catégories
   - **Rapports:** Voir rapports
   - **Équipe:** Gérer le personnel
4. PIN setup (4 digits × 2 confirm)
5. Save → calls `createStaff()` with permissions JSON

**Edit staff screen:**
- Same layout as add, pre-filled
- Can change name, role (resets permission defaults with confirmation), individual toggles, reset PIN
- Deactivate button (soft delete — sets `deletedAt`, user disappears from login grid but sales history preserved)
- Cannot edit or deactivate yourself

---

## 4. Enforcement Points

| Location | Enforcement |
|---|---|
| POS cart | Discount field hidden if `!canApplyDiscount` |
| POS cart | Void/annuler button hidden if `!canVoidSale` |
| Inventory list | Cost price column hidden if `!canViewCostPrice` |
| Inventory add/edit | Cost price field hidden if `!canViewCostPrice` |
| Inventory screen | "Catégories" button hidden if `!canManageCategories` |
| Main nav shell | Reports tab gated by `canViewReports` (replaces current `isOwner` check) |
| Main nav shell | Équipe tab visible only if `canManageStaff` |

All enforcement is purely UI-level (hide/disable). No server-side enforcement needed — this is a local-first app.

---

## 5. DB Migration

Single migration:
```sql
-- Add permissions column to users
ALTER TABLE users ADD COLUMN permissions TEXT;

-- Create categories table
CREATE TABLE categories (
  id TEXT PRIMARY KEY,
  shop_id TEXT NOT NULL,
  name TEXT NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0
);
```

Existing users without `permissions` get defaults derived from their `role` at session load time.

---

## 6. UI Style (Square POS-inspired)

- Staff list: cards with avatar circle (initial letter), name, role badge (colored chip), active dot
- Permission toggles: `SwitchListTile` grouped under section headers, same pattern as Square's permission set editor
- Role selector: `RadioListTile` with subtitle describing what each role can do
- Category list: `ListTile` with trailing product count chip + edit pencil + delete trash icon
- Inline add for categories (no separate screen — Square keeps it fast)

---

## 7. Files Affected / New Files

**New files:**
- `lib/core/models/user_permissions.dart`
- `lib/features/team/ui/team_screen.dart`
- `lib/features/team/ui/add_staff_screen.dart`
- `lib/features/team/ui/staff_permissions_section.dart`
- `lib/features/categories/ui/categories_screen.dart`
- `lib/features/categories/data/category_data_source.dart`
- `lib/features/categories/repository/category_repository.dart`
- `lib/features/categories/providers/category_providers.dart`

**Modified files:**
- `lib/core/database/tables/tables.dart` — add Categories table, permissions column on Users
- `lib/core/database/app_database.dart` — register Categories table, bump schema version
- `lib/features/auth/data/local_auth_data_source.dart` — createStaff accepts permissions
- `lib/features/auth/repository/auth_repository.dart` — createStaff passes permissions
- `lib/features/auth/providers/auth_providers.dart` — expose `session.permissions`
- `lib/core/constants/app_router.dart` — add `/team`, `/team/add`, `/categories` routes
- `lib/shared/widgets/main_shell.dart` — add Équipe tab, update Reports gate
- `lib/features/inventory/ui/add_product_screen.dart` — load categories from DB, hide cost price
- `lib/features/inventory/ui/inventory_screen.dart` — hide cost price column, add categories button
- `lib/features/pos/ui/pos_screen.dart` — hide discount + void based on permissions

---

## 8. Out of Scope

- Server-side permission enforcement (local-first app, not needed for v1.1)
- Manager creating other managers (owner only can manage staff)
- Permission audit log (already have AuditLog table, wire later)
- Multi-device staff sync (v2.0 cloud sync)
