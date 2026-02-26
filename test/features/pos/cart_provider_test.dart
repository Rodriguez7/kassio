import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/features/pos/providers/cart_provider.dart';

void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  test('add item to cart', () {
    container.read(cartProvider.notifier).addItem(
        id: 'p1', name: 'Coca-Cola', price: 0.5);
    final cart = container.read(cartProvider);
    expect(cart.length, 1);
    expect(cart.first.qty, 1);
  });

  test('adding same item increments qty', () {
    container.read(cartProvider.notifier)
      ..addItem(id: 'p1', name: 'Coca-Cola', price: 0.5)
      ..addItem(id: 'p1', name: 'Coca-Cola', price: 0.5);
    expect(container.read(cartProvider).first.qty, 2);
  });

  test('total is sum of subtotals', () {
    container.read(cartProvider.notifier)
      ..addItem(id: 'p1', name: 'A', price: 1.0)
      ..addItem(id: 'p2', name: 'B', price: 2.0);
    final total = container.read(cartTotalProvider);
    expect(total, 3.0);
  });

  test('clear cart empties it', () {
    container.read(cartProvider.notifier).addItem(id: 'p1', name: 'A', price: 1.0);
    container.read(cartProvider.notifier).clear();
    expect(container.read(cartProvider).isEmpty, isTrue);
  });

  test('addItem with qty=5 adds correct quantity for new item', () {
    container.read(cartProvider.notifier).addItem(
        id: 'p1', name: 'Coca-Cola', price: 0.5, qty: 5);
    expect(container.read(cartProvider).first.qty, 5);
  });

  test('addItem with qty on existing item accumulates correctly', () {
    container.read(cartProvider.notifier)
      ..addItem(id: 'p1', name: 'Coca-Cola', price: 0.5, qty: 3)
      ..addItem(id: 'p1', name: 'Coca-Cola', price: 0.5, qty: 7);
    expect(container.read(cartProvider).first.qty, 10);
  });

  test('total respects bulk qty', () {
    container.read(cartProvider.notifier)
        .addItem(id: 'p1', name: 'A', price: 2.0, qty: 10);
    expect(container.read(cartTotalProvider), 20.0);
  });
}
