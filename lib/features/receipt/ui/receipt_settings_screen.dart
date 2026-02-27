import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_providers.dart';
import '../models/receipt_template.dart';
import '../providers/printer_providers.dart';
import '../providers/receipt_template_provider.dart';
import '../services/printer_service.dart';

class ReceiptSettingsScreen extends ConsumerStatefulWidget {
  const ReceiptSettingsScreen({super.key});
  @override
  ConsumerState<ReceiptSettingsScreen> createState() =>
      _ReceiptSettingsScreenState();
}

class _ReceiptSettingsScreenState
    extends ConsumerState<ReceiptSettingsScreen> {
  // Template controllers
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _footerCtrl = TextEditingController();
  bool _showCashier = true;
  bool _showReceiptNo = true;
  bool _showDate = true;
  bool _saving = false;

  // Printer state
  List<BluetoothInfo> _devices = [];
  BluetoothInfo? _selectedDevice;
  bool _loadingDevices = false;
  bool _templateLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadTemplate();
    _loadDevices();
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _footerCtrl.dispose();
    super.dispose();
  }

  void _loadTemplate() {
    if (_templateLoaded) return;
    final template = ref.read(receiptTemplateProvider).valueOrNull;
    if (template == null) return;
    _templateLoaded = true;
    _addressCtrl.text = template.address ?? '';
    _phoneCtrl.text = template.phone ?? '';
    _footerCtrl.text = template.footerMessage ?? '';
    _showCashier = template.showCashierName;
    _showReceiptNo = template.showReceiptNumber;
    _showDate = template.showDate;
  }

  Future<void> _loadDevices() async {
    setState(() => _loadingDevices = true);
    try {
      final devices = await PrinterService.pairedDevices();
      if (!mounted) return;
      setState(() {
        _devices = devices;
        _loadingDevices = false;
      });
      await ref.read(printerProvider.notifier).tryAutoConnect(devices);
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingDevices = false);
    }
  }

  Future<void> _disconnect() =>
      ref.read(printerProvider.notifier).disconnect();

  Future<void> _connect() async {
    if (_selectedDevice == null) return;
    await ref.read(printerProvider.notifier).connect(_selectedDevice!);
  }

  Future<void> _testPrint() async {
    final session = ref.read(sessionProvider);
    final shop = await ref
        .read(localAuthDataSourceProvider)
        .getShopById(session.user!.shopId);
    await PrinterService.printTestSlip(shop?.name ?? 'Kassio');
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final session = ref.read(sessionProvider);
      final shopId = session.user!.shopId;
      final shop =
          await ref.read(localAuthDataSourceProvider).getShopById(shopId);
      final template = ReceiptTemplate(
        shopName: shop?.name ?? '',
        address:
            _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
        phone:
            _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
        footerMessage:
            _footerCtrl.text.trim().isEmpty ? null : _footerCtrl.text.trim(),
        showCashierName: _showCashier,
        showReceiptNumber: _showReceiptNo,
        showDate: _showDate,
      );
      await ref
          .read(authRepositoryProvider)
          .saveReceiptTemplate(shopId, template);
      ref.invalidate(receiptTemplateProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Modèle enregistré')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final printerState = ref.watch(printerProvider);
    // Populate controllers once the FutureProvider resolves (handles async case)
    ref.listen(receiptTemplateProvider, (_, __) => _loadTemplate());

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres du reçu')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Printer card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Imprimante',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              if (_loadingDevices)
                const Center(child: CircularProgressIndicator())
              else if (_devices.isEmpty)
                const Text(
                    'Aucune imprimante Bluetooth appairée.\nAppairez une imprimante dans les paramètres Android.',
                    style: TextStyle(color: Colors.grey))
              else
                DropdownButton<BluetoothInfo>(
                  isExpanded: true,
                  hint: const Text('Sélectionner une imprimante'),
                  value: _selectedDevice,
                  items: _devices
                      .map((d) => DropdownMenuItem(
                            value: d,
                            child: Text(d.name),
                          ))
                      .toList(),
                  onChanged: (d) => setState(() => _selectedDevice = d),
                ),
              const SizedBox(height: 8),
              Text(
                printerState is PrinterConnected
                    ? 'Connectée: ${(printerState as PrinterConnected).device.name}'
                    : printerState is PrinterConnecting
                        ? 'Connexion en cours…'
                        : printerState is PrinterError
                            ? 'Erreur: ${(printerState as PrinterError).message}'
                            : 'Non connectée',
                style: TextStyle(
                  color: printerState is PrinterConnected
                      ? Colors.green
                      : printerState is PrinterError
                          ? Colors.red
                          : Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              Row(children: [
                ElevatedButton(
                  onPressed: _selectedDevice == null ? null : _connect,
                  child: const Text('Connecter'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed:
                      printerState is PrinterConnected ? _testPrint : null,
                  icon: const Icon(Icons.print, size: 18),
                  label: const Text('Tester'),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed:
                      printerState is PrinterConnected ? _disconnect : null,
                  child: const Text('Déconnecter'),
                ),
              ]),
            ]),
          ),
        ),
        const SizedBox(height: 16),

        // Template card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Modèle de reçu',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              TextField(
                controller: _addressCtrl,
                decoration: const InputDecoration(
                    labelText: 'Adresse (optionnel)',
                    hintText: 'Ex: 12 Avenue Kasa-Vubu'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                    labelText: 'Téléphone (optionnel)',
                    hintText: 'Ex: +243 800 000 001'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _footerCtrl,
                decoration: const InputDecoration(
                    labelText: 'Message de pied de page (optionnel)',
                    hintText: 'Ex: Merci pour votre achat!'),
              ),
              const Divider(height: 24),
              SwitchListTile(
                value: _showCashier,
                onChanged: (v) => setState(() => _showCashier = v),
                title: const Text('Afficher le caissier'),
                contentPadding: EdgeInsets.zero,
              ),
              SwitchListTile(
                value: _showReceiptNo,
                onChanged: (v) => setState(() => _showReceiptNo = v),
                title: const Text('Afficher le n° de reçu'),
                contentPadding: EdgeInsets.zero,
              ),
              SwitchListTile(
                value: _showDate,
                onChanged: (v) => setState(() => _showDate = v),
                title: const Text('Afficher la date'),
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Enregistrer'),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
