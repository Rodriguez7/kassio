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

  test('fromJson with malformed JSON returns defaults', () {
    final t = ReceiptTemplate.fromJson('{not valid json}', shopName: 'Shop');
    expect(t.showCashierName, isTrue);
    expect(t.address, isNull);
  });
}
