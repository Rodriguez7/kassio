import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/kassio_prefs.dart';
import '../../../features/auth/providers/auth_providers.dart';

class ShopSetupScreen extends ConsumerStatefulWidget {
  final String shopId;
  const ShopSetupScreen({super.key, required this.shopId});

  @override
  ConsumerState<ShopSetupScreen> createState() => _ShopSetupScreenState();
}

class _ShopSetupScreenState extends ConsumerState<ShopSetupScreen> {
  static const _bgDeep  = Color(0xFF0D0D1A);
  static const _bgSurface = Color(0xFF1A1A2E);
  static const _gold    = Color(0xFFF5A623);
  static const _textSec = Color(0xFFA0A0C0);

  final _nameCtrl = TextEditingController();
  int _step = 0;  // 0 = shop name, 1 = currency
  String _currency = 'CDF';
  bool _saving = false;

  static const _currencies = [
    ('CDF', 'Franc congolais (CDF)'),
    ('USD', 'Dollar américain (USD)'),
    ('EUR', 'Euro (EUR)'),
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_nameCtrl.text.trim().isEmpty) return;
    setState(() => _step = 1);
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    try {
      if (widget.shopId.isNotEmpty) {
        await ref.read(authRepositoryProvider).updateShop(
          widget.shopId,
          name: _nameCtrl.text.trim(),
          currency: _currency,
        );
      }
      await KassioPrefs.setShopSetupDone();
      if (mounted) context.go('/login');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDeep,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress bar
              LinearProgressIndicator(
                value: _step == 0 ? 0.5 : 1.0,
                backgroundColor: _bgSurface,
                valueColor: const AlwaysStoppedAnimation<Color>(_gold),
                minHeight: 4,
                borderRadius: BorderRadius.circular(2),
              ),
              const SizedBox(height: 48),

              if (_step == 0) ..._buildNameStep()
              else ..._buildCurrencyStep(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildNameStep() => [
    const Text('Bienvenue sur Kassio 👋',
        style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    const Text("Comment s'appelle votre boutique ?",
        style: TextStyle(color: Color(0xFFA0A0C0), fontSize: 16)),
    const SizedBox(height: 32),
    TextField(
      controller: _nameCtrl,
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: 'Ex: Boutique Mama Marie',
        hintStyle: const TextStyle(color: Color(0xFF3A3A5C)),
        filled: true,
        fillColor: const Color(0xFF1A1A2E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFF5A623), width: 1.5),
        ),
      ),
    ),
    const Spacer(),
    Align(
      alignment: Alignment.centerRight,
      child: ListenableBuilder(
        listenable: _nameCtrl,
        builder: (_, __) => ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _gold,
            foregroundColor: Colors.black,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
          ),
          onPressed: _nameCtrl.text.trim().isEmpty ? null : _next,
          child: const Text('Suivant →', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ),
    ),
  ];

  List<Widget> _buildCurrencyStep() => [
    const Text('Quelle est votre devise ?',
        style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    const Text('Vous pourrez la changer plus tard dans les paramètres.',
        style: TextStyle(color: Color(0xFFA0A0C0), fontSize: 15)),
    const SizedBox(height: 32),
    ..._currencies.map((c) => RadioListTile<String>(
          value: c.$1,
          groupValue: _currency,
          onChanged: (v) => setState(() => _currency = v!),
          title: Text(c.$2, style: const TextStyle(color: Colors.white)),
          activeColor: _gold,
          contentPadding: EdgeInsets.zero,
        )),
    const Spacer(),
    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton(
          onPressed: () => setState(() => _step = 0),
          child: const Text('← Retour', style: TextStyle(color: Color(0xFFA0A0C0))),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _gold,
            foregroundColor: Colors.black,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
          ),
          onPressed: _saving ? null : _finish,
          child: _saving
              ? const SizedBox(width: 18, height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
              : const Text('Terminer', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    ),
  ];
}
