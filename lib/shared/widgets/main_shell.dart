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
    final perms = session.permissions;

    final destinations = <(String, String, IconData)>[
      ('Caisse', '/pos', Icons.point_of_sale),
      if (session.isManager) ('Stock', '/inventory', Icons.inventory),
      if (perms.canViewReports) ('Rapports', '/reports', Icons.bar_chart),
      if (perms.canManageStaff) ('Équipe', '/team', Icons.group),
    ];

    final currentPath = GoRouterState.of(context).uri.path;
    final selectedIndex = destinations.indexWhere(
        (d) => currentPath.startsWith(d.$2));

    return Scaffold(
      body: child,
      bottomNavigationBar: isKiosk
          ? null
          : NavigationBar(
              selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
              onDestinationSelected: (i) => context.go(destinations[i].$2),
              destinations: destinations
                  .map((d) => NavigationDestination(
                        icon: Icon(d.$3),
                        label: d.$1,
                      ))
                  .toList(),
            ),
    );
  }
}
