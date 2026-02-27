import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:intl/intl.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

export 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart'
    show BluetoothInfo;

import '../models/receipt_template.dart';
import '../../pos/data/sale_data_source.dart';
import '../../pos/providers/currency_provider.dart';

class PrinterService {
  // ── Bluetooth helpers ────────────────────────────────────────────────────

  /// Returns all paired/nearby Bluetooth devices.
  static Future<List<BluetoothInfo>> pairedDevices() =>
      PrintBluetoothThermal.pairedBluetooths;

  /// Connects to a printer by MAC address. Returns true on success.
  static Future<bool> connect(String macAddress) =>
      PrintBluetoothThermal.connect(macPrinterAddress: macAddress);

  /// Returns true if a printer is currently connected.
  static Future<bool> get isConnected => PrintBluetoothThermal.connectionStatus;

  /// Disconnects from the current printer.
  static Future<bool> disconnect() => PrintBluetoothThermal.disconnect;

  // ── ESC/POS bytes builder (pure — no hardware needed) ────────────────────

  /// Builds ESC/POS bytes for a receipt without touching any hardware.
  /// Safe to call in unit tests (requires Flutter binding for asset loading).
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
    final gen = Generator(PaperSize.mm58, profile);
    final fmt = fmtForCode(currency);

    var bytes = <int>[];

    // Reset
    bytes += gen.reset();

    // 1. Shop name — bold, centred
    bytes += gen.text(
      template.shopName,
      styles: const PosStyles(bold: true, align: PosAlign.center),
    );

    // 2. Address (if set) — centred
    if (template.address != null && template.address!.isNotEmpty) {
      bytes += gen.text(
        template.address!,
        styles: const PosStyles(align: PosAlign.center),
      );
    }

    // 3. Phone (if set) — centred
    if (template.phone != null && template.phone!.isNotEmpty) {
      bytes += gen.text(
        template.phone!,
        styles: const PosStyles(align: PosAlign.center),
      );
    }

    // 4. Horizontal rule
    bytes += gen.hr();

    // 5. Items rows: name (truncate to 16 chars), qty x unitPrice, subtotal
    for (final item in items) {
      final nameTruncated = item.name.length > 16
          ? '${item.name.substring(0, 14)}..'
          : item.name;
      final subtotal = item.qty * item.unitPrice;
      final qtyStr = '${item.qty}x${fmt.format(item.unitPrice)}';
      final subtotalStr = fmt.format(subtotal);

      // Row: name (left, 7 cols) | qty (centre, 3 cols) | subtotal (right, 2 cols)
      bytes += gen.row([
        PosColumn(
          text: nameTruncated,
          width: 7,
          styles: const PosStyles(align: PosAlign.left),
        ),
        PosColumn(
          text: qtyStr,
          width: 3,
          styles: const PosStyles(align: PosAlign.center),
        ),
        PosColumn(
          text: subtotalStr,
          width: 2,
          styles: const PosStyles(align: PosAlign.right),
        ),
      ]);
    }

    // 6. Horizontal rule
    bytes += gen.hr();

    // 7. Total row (bold)
    bytes += gen.row([
      PosColumn(
        text: 'TOTAL',
        width: 6,
        styles: const PosStyles(bold: true, align: PosAlign.left),
      ),
      PosColumn(
        text: fmt.format(total),
        width: 6,
        styles: const PosStyles(bold: true, align: PosAlign.right),
      ),
    ]);

    // 8. Cash tendered row
    bytes += gen.row([
      PosColumn(
        text: 'Reçu',
        width: 6,
        styles: const PosStyles(align: PosAlign.left),
      ),
      PosColumn(
        text: fmt.format(cashTendered),
        width: 6,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]);

    // 9. Change row
    bytes += gen.row([
      PosColumn(
        text: 'Monnaie',
        width: 6,
        styles: const PosStyles(align: PosAlign.left),
      ),
      PosColumn(
        text: fmt.format(change),
        width: 6,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]);

    // 10. Horizontal rule
    bytes += gen.hr();

    // 11. Receipt # (if showReceiptNumber)
    if (template.showReceiptNumber) {
      bytes += gen.text('Reçu #$receiptNo');
    }

    // 12. Date (if showDate) — format dd/MM/yyyy HH:mm
    if (template.showDate) {
      final dateStr =
          DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());
      bytes += gen.text(dateStr);
    }

    // 13. Cashier name (if showCashierName)
    if (template.showCashierName) {
      bytes += gen.text('Caissier: $cashierName');
    }

    // 14. Footer message (if set) — centred
    if (template.footerMessage != null &&
        template.footerMessage!.isNotEmpty) {
      bytes += gen.text(
        template.footerMessage!,
        styles: const PosStyles(align: PosAlign.center),
      );
    }

    // 15. Horizontal rule
    bytes += gen.hr();

    // 16. "Powered by Duka" — italic (underline used as closest available), centred
    bytes += gen.text(
      'Powered by Duka',
      styles: const PosStyles(underline: true, align: PosAlign.center),
    );

    // 17. Feed 2 lines
    bytes += gen.feed(2);

    // 18. Cut
    bytes += gen.cut();

    return bytes;
  }

  // ── Print helpers ─────────────────────────────────────────────────────────

  /// Sends raw ESC/POS bytes to the connected printer.
  static Future<bool> printBytes(List<int> bytes) =>
      PrintBluetoothThermal.writeBytes(bytes);

  /// Builds the receipt bytes and sends them to the printer.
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

  /// Prints a short test slip to verify the printer is working.
  static Future<bool> printTestSlip(String shopName) async {
    final profile = await CapabilityProfile.load();
    final gen = Generator(PaperSize.mm58, profile);

    var bytes = <int>[];
    bytes += gen.reset();
    bytes += gen.text(
      'TEST PRINT',
      styles: const PosStyles(bold: true, align: PosAlign.center),
    );
    bytes += gen.text(
      shopName,
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += gen.hr();
    bytes += gen.text(
      'Printer OK',
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += gen.feed(2);
    bytes += gen.cut();

    return printBytes(bytes);
  }
}
