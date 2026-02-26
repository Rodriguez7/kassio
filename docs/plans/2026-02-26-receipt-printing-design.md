# Bluetooth Receipt Printing — Design Document

**Date:** 2026-02-26

---

## Section 1 — App Rename to Duka

- `android:label` in `AndroidManifest.xml` → `"Duka"`
- AppBar title `"Kay POS"` → `"Duka POS"`
- Package name stays `com.kaypos.kay_pos` (no rename needed)

---

## Section 2 — Receipt Template Model

### DB change
Add a nullable column `receipt_config TEXT` to the `shops` table (Drift migration). Nullable = falls back to defaults. Add `last_receipt_no INTEGER NOT NULL DEFAULT 0` for auto-incrementing receipt numbers.

### Dart model

```dart
class ReceiptTemplate {
  final String shopName;        // pre-filled from shops.name (read-only here)
  final String? address;
  final String? phone;
  final String? footerMessage;  // e.g. "Merci pour votre achat!"
  final bool showCashierName;   // default: true
  final bool showReceiptNumber; // default: true
  final bool showDate;          // default: true
}
```

Serialised to/from JSON, stored in `shops.receipt_config`.

### Receipt print order
1. Shop name (bold, centred)
2. Address / phone (if set)
3. Divider `---`
4. Items: `[name] x[qty]  [price]` right-aligned
5. Divider `---`
6. Total + Change
7. Cashier name (if toggle on)
8. Receipt # + date (if toggles on)
9. Footer message (if set)
10. `Powered by Duka` (always, italic, centred)

---

## Section 3 — Bluetooth Printing Architecture

### New package
`print_bluetooth_thermal` added to `pubspec.yaml`.

### Android permissions (AndroidManifest.xml)
`BLUETOOTH`, `BLUETOOTH_ADMIN`, `BLUETOOTH_CONNECT` — package handles Android 12+ runtime request.

### Files
```
lib/features/receipt/
  models/receipt_template.dart
  services/printer_service.dart
  providers/printer_providers.dart
  providers/receipt_template_provider.dart
  ui/sale_confirmation_sheet.dart
  ui/receipt_settings_screen.dart
```

### Providers
- `printerConnectionProvider` — `StateNotifierProvider<PrinterNotifier, PrinterState>`
  - States: `disconnected | scanning | connected(device)`
- `receiptTemplateProvider` — `FutureProvider<ReceiptTemplate>` (loads from shop row)

### PrinterService
- `scanDevices()` → returns bonded Bluetooth devices (no active scan, avoids permission complexity on Android 10)
- `connect(BluetoothDevice)` → opens connection, saves device address to `SharedPreferences` for auto-reconnect
- `printReceipt({Sale, ReceiptTemplate, String currency})` → builds ESC/POS bytes, sends to printer
- Width: auto-detect from printer, fallback 58mm (32 chars)

### Sale confirmation flow
`PaymentModal._confirm()` → instead of `Navigator.pop`, navigate to `SaleConfirmationSheet` (bottom sheet):
- ✓ Vente enregistrée
- **[Imprimer le reçu]** → calls `PrinterService.printReceipt`
- **[Fermer]** → dismisses

---

## Section 4 — Receipt Settings Screen

### Location
New route `/settings/receipt` accessible from the existing nav (owner-only, gated by `UserPermissions.isOwner`).

### Printer card
- List of bonded Bluetooth devices (dropdown)
- "Connecter" button — shows connected device name when active
- "Tester l'impression" button — prints a short test slip

### Template card
- `TextFormField`: Address (optional)
- `TextFormField`: Phone (optional)
- `TextFormField`: Footer message (optional)
- Shop name shown as read-only chip (from `shops.name`)
- `SwitchListTile`: Afficher le caissier (default on)
- `SwitchListTile`: Afficher le n° de reçu (default on)
- `SwitchListTile`: Afficher la date (default on)
- "Enregistrer" → writes JSON to `shops.receipt_config` + updates `receiptTemplateProvider`

---

## Constraints & Non-goals

- No Wi-Fi or USB printing (Bluetooth only for MVP)
- No logo/image printing
- No multi-shop support changes
- No receipt history screen (sale record in DB is sufficient for MVP)
- Package name not renamed (avoid Play Store complications)
