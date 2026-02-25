import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../inventory/providers/inventory_providers.dart';
import '../../auth/providers/auth_providers.dart';
import '../../kiosk/providers/kiosk_provider.dart';
import '../../kiosk/ui/kiosk_overlay.dart';
import '../providers/cart_provider.dart';
import 'payment_modal.dart';

// TODO: add canApplyDiscount UI once cart state supports discount amounts

class PosScreen extends ConsumerWidget {
  const PosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final shopId = session.user?.shopId ?? '';
    final productsAsync = ref.watch(productsProvider(shopId));
    final cart = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);
    final isKiosk = ref.watch(kioskProvider);
    final perms = session.permissions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kay POS'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(child: Text(session.user?.name ?? '')),
          ),
        ],
      ),
      body: Stack(children: [
        Row(children: [
        // Product grid
        Expanded(
          flex: 3,
          child: productsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (products) {
              final active =
                  products.where((p) => p.deletedAt == null).toList();
              return GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 1.1,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8),
                itemCount: active.length,
                itemBuilder: (_, i) {
                  final p = active[i];
                  return GestureDetector(
                    onTap: () => ref
                        .read(cartProvider.notifier)
                        .addItem(id: p.id, name: p.name, price: p.sellPrice),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                                child: Center(
                                    child: Text(p.name[0],
                                        style:
                                            const TextStyle(fontSize: 28)))),
                            Text(p.name,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12)),
                            Text('\$${p.sellPrice.toStringAsFixed(2)}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        // Cart
        Container(
          width: 200,
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Column(children: [
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('Panier',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            Expanded(
              child: cart.isEmpty
                  ? const Center(child: Text('Vide'))
                  : ListView.builder(
                      itemCount: cart.length,
                      itemBuilder: (_, i) {
                        final item = cart[i];
                        return ListTile(
                          dense: true,
                          title: Text(item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          subtitle: Text(
                              '\$${item.unitPrice.toStringAsFixed(2)}'),
                          trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('x${item.qty}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                IconButton(
                                  icon: const Icon(
                                      Icons.remove_circle_outline,
                                      size: 18),
                                  onPressed: () => ref
                                      .read(cartProvider.notifier)
                                      .setQty(item.id, item.qty - 1),
                                ),
                              ]),
                        );
                      }),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: [
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('TOTAL',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('\$${total.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18)),
                    ]),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: cart.isEmpty
                        ? null
                        : () => showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              builder: (_) => const PaymentModal(),
                            ),
                    child: const Text('ENCAISSER'),
                  ),
                ),
                if (perms.canVoidSale)
                  TextButton.icon(
                    onPressed: cart.isEmpty
                        ? null
                        : () => ref.read(cartProvider.notifier).clear(),
                    icon: const Icon(Icons.cancel_outlined, size: 16),
                    label: const Text('Annuler'),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                  )
                else
                  TextButton(
                    onPressed: cart.isEmpty
                        ? null
                        : () => ref.read(cartProvider.notifier).clear(),
                    child: const Text('Vider'),
                  ),
              ]),
            ),
          ]),
        ),
        ]), // end Row
        if (isKiosk) const KioskExitButton(),
      ]), // end Stack
    );
  }
}
