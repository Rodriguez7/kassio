import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_providers.dart';

class PinSetupScreen extends ConsumerStatefulWidget {
  final String email;
  const PinSetupScreen({super.key, required this.email});
  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  final _nameCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurer votre compte')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Votre nom')),
          const SizedBox(height: 16),
          TextField(
              controller: _pinCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration:
                  const InputDecoration(labelText: 'Créer un PIN (4 chiffres)')),
          TextField(
              controller: _confirmCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: const InputDecoration(labelText: 'Confirmer le PIN')),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () async {
              if (_pinCtrl.text != _confirmCtrl.text) {
                setState(
                    () => _error = 'Les codes PIN ne correspondent pas');
                return;
              }
              await ref.read(authRepositoryProvider).createOwnerAfterOtp(
                    name: _nameCtrl.text.trim(),
                    email: widget.email,
                    pin: _pinCtrl.text,
                  );
              if (mounted) context.go('/login');
            },
            child: const Text('Terminer'),
          ),
        ]),
      ),
    );
  }
}
