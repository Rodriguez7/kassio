import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../pos/data/sale_data_source.dart';
import '../../pos/providers/currency_provider.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/printer_providers.dart';
import '../providers/receipt_template_provider.dart';
import '../services/printer_service.dart';

class SaleConfirmationSheet extends ConsumerStatefulWidget {
  final String saleId;
  final int receiptNo;
  final List<SaleLineItem> items;
  final double total;
  final double cashTendered;
  final double change;

  const SaleConfirmationSheet({
    super.key,
    required this.saleId,
    required this.receiptNo,
    required this.items,
    required this.total,
    required this.cashTendered,
    required this.change,
  });

  @override
  ConsumerState<SaleConfirmationSheet> createState() =>
      _SaleConfirmationSheetState();
}

class _SaleConfirmationSheetState
    extends ConsumerState<SaleConfirmationSheet> {
  bool _printing = false;
  String? _printError;

  Future<void> _print() async {
    final printerState = ref.read(printerProvider);
    if (printerState is! PrinterConnected) {
      setState(() => _printError =
          'Aucune imprimante connectée.\nConfigurez une imprimante dans les paramètres.');
      return;
    }

    setState(() {
      _printing = true;
      _printError = null;
    });
    try {
      final templateAsync = ref.read(receiptTemplateProvider);
      final template = templateAsync.valueOrNull;
      if (template == null) {
        setState(() => _printError = 'Modèle de reçu non disponible');
        return;
      }
      final session = ref.read(sessionProvider);
      final shop = await ref
          .read(localAuthDataSourceProvider)
          .getShopById(session.user!.shopId);
      final currency = shop?.currency ?? 'USD';

      final ok = await PrinterService.printReceipt(
        template: template,
        items: widget.items,
        total: widget.total,
        cashTendered: widget.cashTendered,
        change: widget.change,
        cashierName: session.user?.name ?? '',
        receiptNo: widget.receiptNo,
        currency: currency,
      );
      if (!ok && mounted) {
        setState(() =>
            _printError = 'Impression échouée. Vérifiez l\'imprimante.');
      } else if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) setState(() => _printError = e.toString());
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = ref.watch(currencyProvider);
    final printerState = ref.watch(printerProvider);
    final isConnected = printerState is PrinterConnected;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.check_circle, color: Colors.green, size: 48),
        const SizedBox(height: 12),
        const Text('Vente enregistrée',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('Reçu #${widget.receiptNo} — ${fmt.format(widget.total)}',
            style: const TextStyle(color: Colors.grey)),
        if (_printError != null) ...[
          const SizedBox(height: 8),
          Text(_printError!,
              style: const TextStyle(color: Colors.red, fontSize: 13),
              textAlign: TextAlign.center),
        ],
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: (_printing || !isConnected) ? null : _print,
            icon: _printing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.print),
            label: Text(isConnected ? 'Imprimer le reçu' : 'Pas d\'imprimante'),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ),
        const SizedBox(height: 8),
      ]),
    );
  }
}
