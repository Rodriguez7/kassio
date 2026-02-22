import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_providers.dart';

class UserSelectScreen extends ConsumerWidget {
  const UserSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(authRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kay POS')),
      body: FutureBuilder(
        future: repo.getDeviceUsers(),
        builder: (context, snapshot) {
          final users = snapshot.data ?? [];

          if (users.isEmpty) {
            return Center(
              child: ElevatedButton(
                onPressed: () => context.go('/register/phone'),
                child: const Text('Créer un compte'),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, childAspectRatio: 0.8),
            itemCount: users.length,
            itemBuilder: (_, i) {
              final user = users[i];
              return GestureDetector(
                onTap: () => context.go('/pin-entry/${user.id}'),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 36,
                      child: Text(user.name[0].toUpperCase(),
                          style: const TextStyle(fontSize: 24)),
                    ),
                    const SizedBox(height: 8),
                    Text(user.name, textAlign: TextAlign.center),
                    Text(user.role,
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
