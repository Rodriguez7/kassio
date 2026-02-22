import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/providers/auth_providers.dart';
import '../../features/kiosk/providers/kiosk_provider.dart';

class MainShell extends ConsumerWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final isKiosk = ref.watch(kioskProvider);

    return Scaffold(
      body: child,
      bottomNavigationBar: isKiosk
          ? null
          : NavigationBar(
              onDestinationSelected: (i) {
                switch (i) {
                  case 0:
                    context.go('/pos');
                  case 1:
                    context.go('/inventory');
                  case 2:
                    if (session.isOwner) context.go('/reports');
                }
              },
              destinations: [
                const NavigationDestination(
                    icon: Icon(Icons.point_of_sale), label: 'Caisse'),
                if (session.isManager)
                  const NavigationDestination(
                      icon: Icon(Icons.inventory), label: 'Stock'),
                if (session.isOwner)
                  const NavigationDestination(
                      icon: Icon(Icons.bar_chart), label: 'Rapports'),
              ],
            ),
    );
  }
}
