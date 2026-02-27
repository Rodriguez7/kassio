import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_providers.dart';
import '../models/receipt_template.dart';

/// Loads the ReceiptTemplate for the currently logged-in shop.
/// Returns null if no session is active.
final receiptTemplateProvider = FutureProvider<ReceiptTemplate?>((ref) async {
  final session = ref.watch(sessionProvider);
  final shopId = session.user?.shopId;
  if (shopId == null) return null;
  return ref.read(authRepositoryProvider).getReceiptTemplate(shopId);
});
