import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/inventory_providers.dart';
import '../../../features/auth/providers/auth_providers.dart';
import '../../pos/providers/currency_provider.dart';
import 'add_product_screen.dart';
import 'stock_adjust_sheet.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final shopId = session.user?.shopId ?? '';
    final productsAsync = ref.watch(productsProvider(shopId));
    final perms = session.permissions;
    final fmt = ref.watch(currencyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock'),
        actions: [
          if (perms.canManageCategories)
            IconButton(
              icon: const Icon(Icons.category),
              tooltip: 'Catégories',
              onPressed: () => context.push('/categories'),
            ),
        ],
      ),
      floatingActionButton: session.isManager
          ? FloatingActionButton(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AddProductScreen())),
              child: const Icon(Icons.add),
            )
          : null,
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
        data: (products) => ListView.builder(
          itemCount: products.length,
          itemBuilder: (_, i) {
            final p = products[i];
            final isLow = p.stockQty <= p.lowStockThreshold;
            return ListTile(
              leading: CircleAvatar(child: Text(p.name[0])),
              title: Text(p.name),
              subtitle: Text(p.category),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                if (perms.canViewCostPrice && p.costPrice != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(
                      'Achat: ${fmt.format(p.costPrice!)}',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ),
                if (isLow)
                  const Icon(Icons.warning, color: Colors.orange, size: 16),
                Text('${p.stockQty} unités',
                    style: TextStyle(
                        color: isLow ? Colors.orange : null,
                        fontWeight: isLow ? FontWeight.bold : null)),
              ]),
              onLongPress: session.isManager
                  ? () => showModalBottomSheet(
                        context: context,
                        builder: (_) => StockAdjustSheet(product: p),
                      )
                  : null,
            );
          },
        ),
      ),
    );
  }
}
