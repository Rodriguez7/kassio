import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../inventory/providers/inventory_providers.dart';
import '../../auth/providers/auth_providers.dart';
import '../../kiosk/providers/kiosk_provider.dart';
import '../../kiosk/ui/kiosk_overlay.dart';
import '../../kiosk/ui/kiosk_toggle.dart';
import '../providers/cart_provider.dart';
import '../providers/currency_provider.dart';
import 'payment_modal.dart';

// TODO: add canApplyDiscount UI once cart state supports discount amounts

class PosScreen extends ConsumerStatefulWidget {
  const PosScreen({super.key});
  @override
  ConsumerState<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends ConsumerState<PosScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showQtyDialog({
    required BuildContext context,
    required String id,
    required String name,
    required double price,
    int initialQty = 1,
    bool isEdit = false,
  }) {
    showDialog(
      context: context,
      builder: (_) => _QtyDialog(
        productName: name,
        initialQty: initialQty,
        isEdit: isEdit,
        onConfirm: (qty) {
          if (isEdit) {
            ref.read(cartProvider.notifier).setQty(id, qty);
          } else {
            ref.read(cartProvider.notifier).addItem(
                  id: id,
                  name: name,
                  price: price,
                  qty: qty,
                );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final shopId = session.user?.shopId ?? '';
    final productsAsync = ref.watch(productsProvider(shopId));
    final cart = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);
    final isKiosk = ref.watch(kioskProvider);
    final perms = session.permissions;
    final fmt = ref.watch(currencyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Duka POS'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(child: Text(session.user?.name ?? '')),
          ),
          if (session.isOwner)
            PopupMenuButton<String>(
              icon: const Icon(Icons.settings),
              onSelected: (v) {
                if (v == 'receipt') context.go('/settings/receipt');
                if (v == 'kiosk') {
                  showModalBottomSheet(
                    context: context,
                    builder: (_) => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: KioskToggle(),
                    ),
                  );
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                    value: 'receipt', child: Text('Paramètres reçu')),
                const PopupMenuItem(
                    value: 'kiosk', child: Text('Mode kiosque')),
              ],
            ),
        ],
      ),
      body: Stack(children: [
        Column(children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Rechercher un produit…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                isDense: true,
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Row(children: [
              // Product grid — 60%
              Expanded(
                flex: 3,
                child: productsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('$e')),
                  data: (products) {
                    final filtered = products
                        .where((p) =>
                            p.deletedAt == null &&
                            (_query.isEmpty ||
                                p.name
                                    .toLowerCase()
                                    .contains(_query.toLowerCase())))
                        .toList();
                    if (filtered.isEmpty) {
                      return const Center(child: Text('Aucun produit trouvé'));
                    }
                    return GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              childAspectRatio: 1.0,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) {
                        final p = filtered[i];
                        return GestureDetector(
                          onTap: () => ref
                              .read(cartProvider.notifier)
                              .addItem(
                                  id: p.id,
                                  name: p.name,
                                  price: p.sellPrice),
                          onLongPress: () => _showQtyDialog(
                            context: context,
                            id: p.id,
                            name: p.name,
                            price: p.sellPrice,
                          ),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                      child: Center(
                                          child: Text(p.name[0],
                                              style: const TextStyle(
                                                  fontSize: 24)))),
                                  Text(p.name,
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 11)),
                                  Text(fmt.format(p.sellPrice),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11)),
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
              // Cart panel — 40%
              Expanded(
                flex: 2,
                child: Container(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Column(children: [
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('Panier',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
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
                                  subtitle: Text(fmt.format(item.unitPrice)),
                                  trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        GestureDetector(
                                          onTap: () => _showQtyDialog(
                                            context: context,
                                            id: item.id,
                                            name: item.name,
                                            price: item.unitPrice,
                                            initialQty: item.qty,
                                            isEdit: true,
                                          ),
                                          child: Text('x${item.qty}',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold)),
                                        ),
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
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              Text(fmt.format(total),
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
                                : () =>
                                    ref.read(cartProvider.notifier).clear(),
                            icon: const Icon(Icons.cancel_outlined, size: 16),
                            label: const Text('Annuler'),
                            style: TextButton.styleFrom(
                                foregroundColor: Colors.red),
                          )
                        else
                          TextButton(
                            onPressed: cart.isEmpty
                                ? null
                                : () =>
                                    ref.read(cartProvider.notifier).clear(),
                            child: const Text('Vider'),
                          ),
                      ]),
                    ),
                  ]),
                ),
              ),
            ]),
          ),
        ]),
        if (isKiosk) const KioskExitButton(),
      ]),
    );
  }
}

class _QtyDialog extends StatefulWidget {
  final String productName;
  final int initialQty;
  final bool isEdit;
  final void Function(int qty) onConfirm;

  const _QtyDialog({
    required this.productName,
    required this.initialQty,
    required this.isEdit,
    required this.onConfirm,
  });

  @override
  State<_QtyDialog> createState() => _QtyDialogState();
}

class _QtyDialogState extends State<_QtyDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialQty.toString());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.productName,
          maxLines: 1, overflow: TextOverflow.ellipsis),
      content: TextField(
        controller: _ctrl,
        keyboardType: TextInputType.number,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Quantité'),
        onSubmitted: (_) => _confirm(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: _confirm,
          child: Text(widget.isEdit ? 'OK' : 'Ajouter'),
        ),
      ],
    );
  }

  void _confirm() {
    final qty = int.tryParse(_ctrl.text) ?? 0;
    if (qty < 0) return;
    Navigator.pop(context);
    widget.onConfirm(qty);
  }
}
