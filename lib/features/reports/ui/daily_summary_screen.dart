import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/reports_providers.dart';
import '../../auth/providers/auth_providers.dart';

class DailySummaryScreen extends ConsumerWidget {
  const DailySummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final shopId = session.user?.shopId ?? '';
    final summaryAsync = ref.watch(dailySummaryProvider(shopId));
    final today = DateFormat('EEE dd MMM yyyy', 'fr_FR').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Résumé du jour'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(dailySummaryProvider),
          ),
        ],
      ),
      body: summaryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (summary) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(today.toUpperCase(),
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 16),

            _StatCard(
                label: 'Ventes totales',
                value: '\$${summary.totalSales.toStringAsFixed(2)}',
                large: true),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                  child: _StatCard(
                      label: 'Transactions',
                      value: '${summary.transactionCount}')),
              const SizedBox(width: 8),
              Expanded(
                  child: _StatCard(
                      label: 'Vente moyenne',
                      value:
                          '\$${summary.avgTransaction.toStringAsFixed(2)}')),
            ]),
            if (summary.grossProfit != null) ...[
              const SizedBox(height: 8),
              _StatCard(
                  label: 'Bénéfice brut',
                  value: '\$${summary.grossProfit!.toStringAsFixed(2)}',
                  color: Colors.green.shade50),
            ],

            if (summary.topProducts.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text('Meilleurs produits',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ...summary.topProducts.asMap().entries.map((e) => ListTile(
                    dense: true,
                    leading: CircleAvatar(
                        radius: 14,
                        child: Text('${e.key + 1}',
                            style: const TextStyle(fontSize: 12))),
                    title: Text(e.value.name),
                    trailing: Text(
                        '\$${e.value.totalRevenue.toStringAsFixed(2)} '
                        '(${e.value.totalQty}x)',
                        style:
                            const TextStyle(fontWeight: FontWeight.bold)),
                  )),
            ],

            if (summary.lowStockCount > 0) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange),
                ),
                child: Row(children: [
                  const Icon(Icons.warning, color: Colors.orange),
                  const SizedBox(width: 8),
                  Text(
                      '${summary.lowStockCount} produit(s) en stock faible',
                      style: const TextStyle(color: Colors.orange)),
                ]),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final bool large;
  final Color? color;

  const _StatCard(
      {required this.label,
      required this.value,
      this.large = false,
      this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 4),
        Text(value,
            style: large
                ? const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)
                : const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ]),
    );
  }
}
