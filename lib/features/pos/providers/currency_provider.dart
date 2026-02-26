import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../auth/providers/auth_providers.dart';
import '../../../core/database/app_database.dart';

/// Returns a [NumberFormat] for the given ISO 4217 currency code.
/// Exported (not private) so it can be unit-tested directly.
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
    default: // USD and unknown codes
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
/// Falls back to USD format if the shop is not yet loaded.
final currencyProvider = Provider<NumberFormat>((ref) {
  final shopAsync = ref.watch(shopProvider);
  final code = shopAsync.valueOrNull?.currency ?? 'USD';
  return fmtForCode(code);
});
