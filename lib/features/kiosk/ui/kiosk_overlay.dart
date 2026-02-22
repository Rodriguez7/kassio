import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/kiosk_provider.dart';
import '../../auth/providers/auth_providers.dart';

class KioskExitButton extends ConsumerStatefulWidget {
  const KioskExitButton({super.key});
  @override
  ConsumerState<KioskExitButton> createState() => _KioskExitButtonState();
}

class _KioskExitButtonState extends ConsumerState<KioskExitButton> {
  bool _showPinEntry = false;
  String _pin = '';
  String? _error;

  void _onDigit(String digit) {
    if (_pin.length >= 4) return;
    setState(() => _pin += digit);
    if (_pin.length == 4) _verify();
  }

  Future<void> _verify() async {
    final session = ref.read(sessionProvider);
    final userId = session.user?.id;
    if (userId == null) return;

    final repo = ref.read(authRepositoryProvider);
    final valid = await repo.verifyPin(userId, _pin);

    if (valid && session.isOwner) {
      await ref.read(kioskProvider.notifier).disable();
      setState(() {
        _showPinEntry = false;
        _pin = '';
        _error = null;
      });
    } else {
      setState(() {
        _error = 'PIN incorrect ou accès refusé';
        _pin = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_showPinEntry) {
      return Positioned(
        bottom: 16,
        right: 16,
        child: FloatingActionButton.small(
          onPressed: () => setState(() => _showPinEntry = true),
          child: const Icon(Icons.lock),
        ),
      );
    }

    return Positioned.fill(
      child: Container(
        color: Colors.black87,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Code PIN propriétaire',
                style: TextStyle(color: Colors.white, fontSize: 18)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                  4,
                  (i) => Container(
                        margin: const EdgeInsets.all(8),
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              i < _pin.length ? Colors.white : Colors.grey,
                        ),
                      )),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(8),
                child:
                    Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 24),
            for (final row in [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
              ['', '0', '⌫']
            ])
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: row
                    .map((d) => SizedBox(
                          width: 80,
                          height: 64,
                          child: d.isEmpty
                              ? const SizedBox()
                              : TextButton(
                                  onPressed: () => d == '⌫'
                                      ? setState(() => _pin = _pin.isEmpty
                                          ? ''
                                          : _pin.substring(
                                              0, _pin.length - 1))
                                      : _onDigit(d),
                                  child: Text(d,
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 24)),
                                ),
                        ))
                    .toList(),
              ),
            TextButton(
              onPressed: () => setState(() {
                _showPinEntry = false;
                _pin = '';
                _error = null;
              }),
              child: const Text('Annuler',
                  style: TextStyle(color: Colors.grey)),
            ),
          ],
        ),
      ),
    );
  }
}
