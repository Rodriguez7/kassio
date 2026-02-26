import 'package:flutter_riverpod/flutter_riverpod.dart';

class CartItem {
  final String id;
  final String name;
  final double unitPrice;
  int qty;

  CartItem({required this.id, required this.name,
      required this.unitPrice, this.qty = 1});

  double get subtotal => unitPrice * qty;
}

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem({
    required String id,
    required String name,
    required double price,
    int qty = 1,
  }) {
    final idx = state.indexWhere((i) => i.id == id);
    if (idx >= 0) {
      final updated = [...state];
      updated[idx].qty += qty;
      state = updated;
    } else {
      state = [
        ...state,
        CartItem(id: id, name: name, unitPrice: price, qty: qty),
      ];
    }
  }

  void removeItem(String id) =>
      state = state.where((i) => i.id != id).toList();

  void setQty(String id, int qty) {
    if (qty <= 0) {
      removeItem(id);
      return;
    }
    state = [for (final i in state) i.id == id ? (i..qty = qty) : i];
  }

  void clear() => state = [];
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>(
  (_) => CartNotifier(),
);

final cartTotalProvider = Provider<double>(
  (ref) => ref.watch(cartProvider).fold(0, (sum, i) => sum + i.subtotal),
);
