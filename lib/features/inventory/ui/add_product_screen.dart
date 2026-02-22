import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/inventory_providers.dart';
import '../../../features/auth/providers/auth_providers.dart';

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
  String _category = 'General';

  final _categories = [
    'General',
    'Boissons',
    'Alimentaire',
    'Cosmétiques',
    'Téléphonie',
    'Hygiène'
  ];

  @override
  Widget build(BuildContext context) {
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
          DropdownButtonFormField<String>(
            value: _category,
            items: _categories
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => setState(() => _category = v!),
            decoration: const InputDecoration(labelText: 'Catégorie'),
          ),
          const SizedBox(height: 12),
          TextField(
              controller: _price,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Prix de vente *')),
          TextField(
              controller: _cost,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: "Prix d'achat (optionnel)")),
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
                    costPrice: double.tryParse(_cost.text),
                    category: _category,
                    initialStock: int.tryParse(_stock.text) ?? 0,
                    lowStockThreshold: int.tryParse(_threshold.text) ?? 5,
                  );
              ref.invalidate(productsProvider);
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ]),
      ),
    );
  }
}
