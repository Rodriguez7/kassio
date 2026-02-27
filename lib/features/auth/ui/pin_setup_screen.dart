import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_providers.dart';
import '../../../core/utils/kassio_prefs.dart';

class PinSetupScreen extends ConsumerStatefulWidget {
  final String name;
  final String email;
  const PinSetupScreen({super.key, required this.name, required this.email});
  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  final _pinCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  String _currency = 'USD';

  static const _currencies = [
    ('USD', 'USD – US Dollar'),
    ('CDF', 'CDF – Franc Congolais'),
    ('EUR', 'EUR – Euro'),
    ('XOF', 'XOF – Franc CFA (UEMOA)'),
    ('XAF', 'XAF – Franc CFA (CEMAC)'),
    ('GBP', 'GBP – Livre sterling'),
  ];

  @override
  void dispose() {
    _pinCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Créer votre PIN')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          Text(
            'Bonjour ${widget.name} ! Choisissez un code PIN à 4 chiffres pour vous connecter rapidement.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _pinCtrl,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            decoration: const InputDecoration(labelText: 'PIN (4 chiffres)'),
          ),
          TextField(
            controller: _confirmCtrl,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            decoration: const InputDecoration(labelText: 'Confirmer le PIN'),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _currency,
            decoration: const InputDecoration(labelText: 'Devise de la boutique'),
            items: _currencies
                .map((c) => DropdownMenuItem(value: c.$1, child: Text(c.$2)))
                .toList(),
            onChanged: (v) => setState(() => _currency = v ?? 'USD'),
          ),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Terminer'),
            ),
          ),
        ]),
      ),
    );
  }

  Future<void> _submit() async {
    if (_pinCtrl.text.length < 4) {
      setState(() => _error = 'Le PIN doit contenir 4 chiffres');
      return;
    }
    if (_pinCtrl.text != _confirmCtrl.text) {
      setState(() => _error = 'Les codes PIN ne correspondent pas');
      return;
    }

    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authRepositoryProvider).createOwner(
            name: widget.name,
            email: widget.email,
            pin: _pinCtrl.text,
            currency: _currency,
          );
      if (mounted) {
        final done = await KassioPrefs.isShopSetupDone();
        if (!mounted) return;
        if (done) {
          context.go('/login');
        } else {
          final users = await ref.read(authRepositoryProvider).getDeviceUsers();
          if (!mounted) return;
          final shopId = users.isNotEmpty ? users.first.shopId : '';
          context.go('/setup/shop', extra: shopId);
        }
      }
    } catch (e) {
      setState(() => _error = 'Erreur lors de la création du compte');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
}
