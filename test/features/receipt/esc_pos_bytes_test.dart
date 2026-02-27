import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/features/receipt/services/printer_service.dart';
import 'package:kay_pos/features/receipt/models/receipt_template.dart';
import 'package:kay_pos/features/pos/data/sale_data_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  test('buildReceiptBytes with showCashierName=false completes without error', () async {
    final template = ReceiptTemplate(
      shopName: 'Shop',
      showCashierName: false,
      showReceiptNumber: false,
      showDate: false,
    );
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
