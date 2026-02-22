import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/kiosk_provider.dart';
import '../../auth/providers/auth_providers.dart';

class KioskToggle extends ConsumerWidget {
  const KioskToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isKiosk = ref.watch(kioskProvider);
    final session = ref.watch(sessionProvider);

    if (!session.isOwner) return const SizedBox.shrink();

    return SwitchListTile(
      title: const Text('Mode caisse'),
      subtitle: const Text("Verrouille l'app pour le caissier"),
      value: isKiosk,
      onChanged: (v) => v
          ? ref.read(kioskProvider.notifier).enable()
          : ref.read(kioskProvider.notifier).disable(),
    );
  }
}
