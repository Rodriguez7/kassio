import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/inventory_providers.dart';
import '../../../features/auth/providers/auth_providers.dart';
import '../../../features/categories/providers/category_providers.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key});
  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _cost = TextEditingController();
  final _stock = TextEditingController(text: '0');
  final _threshold = TextEditingController(text: '5');
  String? _category;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _cost.dispose();
    _stock.dispose();
    _threshold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final shopId = session.user?.shopId ?? '';
    final perms = session.permissions;
    final catsAsync = ref.watch(categoriesProvider(shopId));

    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter un produit')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(
              controller: _name,
              decoration:
                  const InputDecoration(labelText: 'Nom du produit *')),
          const SizedBox(height: 12),
          catsAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => const SizedBox.shrink(),
            data: (cats) {
              // Ensure selected category is valid
              final catNames = cats.map((c) => c.name).toList();
              if (_category == null || !catNames.contains(_category)) {
                _category = catNames.isNotEmpty ? catNames.first : 'General';
              }
              return DropdownButtonFormField<String>(
                initialValue: _category,
                items: catNames
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v!),
                decoration: const InputDecoration(labelText: 'Catégorie'),
              );
            },
          ),
          const SizedBox(height: 12),
          TextField(
              controller: _price,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Prix de vente *')),
          if (perms.canViewCostPrice) ...[
            const SizedBox(height: 12),
            TextField(
                controller: _cost,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: "Prix d'achat (optionnel)")),
          ],
          TextField(
              controller: _stock,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stock initial')),
          TextField(
              controller: _threshold,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: "Seuil d'alerte stock")),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () async {
              final session = ref.read(sessionProvider);
              await ref.read(productRepositoryProvider).addProduct(
                    shopId: session.user!.shopId,
                    name: _name.text.trim(),
                    sellPrice: double.tryParse(_price.text) ?? 0,
                    costPrice: perms.canViewCostPrice
                        ? double.tryParse(_cost.text)
                        : null,
                    category: _category ?? 'General',
                    initialStock: int.tryParse(_stock.text) ?? 0,
                    lowStockThreshold: int.tryParse(_threshold.text) ?? 5,
                  );
              ref.invalidate(productsProvider);
              if (!mounted) return;
              Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ]),
      ),
    );
  }
}
