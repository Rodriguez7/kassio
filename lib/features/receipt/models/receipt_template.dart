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
    try {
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
    } catch (_) {
      return ReceiptTemplate.defaults(shopName: shopName);
    }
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
