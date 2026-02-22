import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_providers.dart';

class PinEntryScreen extends ConsumerStatefulWidget {
  final String userId;
  const PinEntryScreen({super.key, required this.userId});

  @override
  ConsumerState<PinEntryScreen> createState() => _PinEntryScreenState();
}

class _PinEntryScreenState extends ConsumerState<PinEntryScreen> {
  String _pin = '';
  String? _error;

  void _onDigit(String digit) {
    if (_pin.length >= 4) return;
    setState(() => _pin += digit);
    if (_pin.length == 4) _submit();
  }

  void _onDelete() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _submit() async {
    final repo = ref.read(authRepositoryProvider);
    final locked = await repo.isLocked(widget.userId);
    if (locked) {
      setState(() {
        _error = 'Compte verrouillé';
        _pin = '';
      });
      return;
    }
    final valid = await repo.verifyPin(widget.userId, _pin);
    if (valid) {
      final db = ref.read(databaseProvider);
      final user = await (db.select(db.users)
            ..where((u) => u.id.equals(widget.userId)))
          .getSingleOrNull();
      ref.read(sessionProvider.notifier).state = SessionState(user: user);
      if (mounted) context.go('/pos');
    } else {
      setState(() {
        _error = 'Code PIN incorrect';
        _pin = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kay POS')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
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
                        color: i < _pin.length
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey.shade300,
                      ),
                    )),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 32),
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
                                onPressed: () =>
                                    d == '⌫' ? _onDelete() : _onDigit(d),
                                child:
                                    Text(d, style: const TextStyle(fontSize: 24)),
                              ),
                      ))
                  .toList(),
            ),
        ],
      ),
    );
  }
}
