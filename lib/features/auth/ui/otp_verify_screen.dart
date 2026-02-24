import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_providers.dart';

class OtpVerifyScreen extends ConsumerStatefulWidget {
  final String email;
  const OtpVerifyScreen({super.key, required this.email});
  @override
  ConsumerState<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends ConsumerState<OtpVerifyScreen> {
  final _ctrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vérification')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          Text(
            'Un code a été envoyé à ${widget.email}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _ctrl,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(labelText: 'Code reçu par email'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          ElevatedButton(
            onPressed: _loading
                ? null
                : () async {
                    setState(() { _loading = true; _error = null; });
                    try {
                      final ok = await ref
                          .read(authRepositoryProvider)
                          .verifyOtp(widget.email, _ctrl.text.trim());
                      if (!mounted) return;
                      if (ok) {
                        context.go('/register/pin-setup', extra: widget.email);
                      } else {
                        setState(() => _error = 'Code invalide ou expiré');
                      }
                    } catch (e) {
                      setState(() => _error = 'Erreur: ${e.toString()}');
                    } finally {
                      if (mounted) setState(() => _loading = false);
                    }
                  },
            child: _loading
                ? const CircularProgressIndicator()
                : const Text('Vérifier'),
          ),
        ]),
      ),
    );
  }
}
