import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../providers/inventory_providers.dart';
import '../../../features/auth/providers/auth_providers.dart';

class StockAdjustSheet extends ConsumerStatefulWidget {
  final Product product;
  const StockAdjustSheet({super.key, required this.product});
  @override
  ConsumerState<StockAdjustSheet> createState() => _StockAdjustSheetState();
}

class _StockAdjustSheetState extends ConsumerState<StockAdjustSheet> {
  final _qty = TextEditingController();
  String _reason = 'Recomptage';
  bool _isAdd = true;

  final _reasons = [
    'Endommagé',
    'Expiré',
    'Usage personnel',
    'Recomptage',
    'Livraison fournisseur'
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Ajuster: ${widget.product.name}',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            child: TextField(
                controller: _qty,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Quantité')),
          ),
          const SizedBox(width: 16),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('+')),
              ButtonSegment(value: false, label: Text('-')),
            ],
            selected: {_isAdd},
            onSelectionChanged: (s) => setState(() => _isAdd = s.first),
          ),
        ]),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _reason,
          items: _reasons
              .map((r) => DropdownMenuItem(value: r, child: Text(r)))
              .toList(),
          onChanged: (v) => setState(() => _reason = v!),
          decoration: const InputDecoration(labelText: 'Motif'),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () async {
            final qty = int.tryParse(_qty.text) ?? 0;
            final session = ref.read(sessionProvider);
            await ref.read(productRepositoryProvider).adjustStock(
                  productId: widget.product.id,
                  qtyChange: _isAdd ? qty : -qty,
                  reason: _reason,
                  userId: session.user!.id,
                  shopId: session.user!.shopId,
                );
            ref.invalidate(productsProvider);
            if (!mounted) return;
            Navigator.pop(context);
          },
          child: const Text('Confirmer'),
        ),
        const SizedBox(height: 16),
      ]),
    );
  }
}
