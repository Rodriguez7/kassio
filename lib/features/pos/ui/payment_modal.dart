import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/cart_provider.dart';
import '../providers/currency_provider.dart';
import '../providers/pos_providers.dart';
import '../repository/sale_repository.dart';
import '../../auth/providers/auth_providers.dart';
import '../../inventory/providers/inventory_providers.dart';
import '../../receipt/ui/sale_confirmation_sheet.dart';

class PaymentModal extends ConsumerStatefulWidget {
  const PaymentModal({super.key});
  @override
  ConsumerState<PaymentModal> createState() => _PaymentModalState();
}

class _PaymentModalState extends ConsumerState<PaymentModal> {
  final _ctrl = TextEditingController();
  double? _change;

  void _calculate() {
    final tendered = double.tryParse(_ctrl.text) ?? 0;
    final total = ref.read(cartTotalProvider);
    setState(() => _change = tendered - total);
  }

  Future<void> _confirm() async {
    final session = ref.read(sessionProvider);
    final cart = ref.read(cartProvider);
    final cashTendered = double.tryParse(_ctrl.text) ?? 0;
    final total = ref.read(cartTotalProvider);

    final items = cart
        .map((i) => SaleLineItem(
              productId: i.id,
              name: i.name,
              qty: i.qty,
              unitPrice: i.unitPrice,
            ))
        .toList();

    final result = await ref.read(saleRepositoryProvider).recordSale(
          shopId: session.user!.shopId,
          userId: session.user!.id,
          items: items,
          cashTendered: cashTendered,
        );

    ref.read(cartProvider.notifier).clear();
    ref.invalidate(productsProvider);

    if (!mounted) return;
    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => SaleConfirmationSheet(
        saleId: result.saleId,
        receiptNo: result.receiptNo,
        items: items,
        total: total,
        cashTendered: cashTendered,
        change: cashTendered - total,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = ref.watch(cartTotalProvider);
    final fmt = ref.watch(currencyProvider);
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Total: ${fmt.format(total)}',
            style:
                const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        TextField(
          controller: _ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration:
              const InputDecoration(labelText: 'Montant reçu'),
          onChanged: (_) => _calculate(),
        ),
        if (_change != null) ...[
          const SizedBox(height: 12),
          Text(
            _change! >= 0
                ? 'Monnaie: ${fmt.format(_change!)}'
                : 'Montant insuffisant',
            style: TextStyle(
                fontSize: 18,
                color: _change! >= 0 ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold),
          ),
        ],
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: (_change == null || _change! < 0) ? null : _confirm,
            child: const Text('Confirmer la vente'),
          ),
        ),
        const SizedBox(height: 16),
      ]),
    );
  }
}
