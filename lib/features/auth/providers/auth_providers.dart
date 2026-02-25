import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/database/app_database.dart';
import '../../../core/models/user_permissions.dart';
import '../data/local_auth_data_source.dart';
import '../repository/auth_repository.dart';

// Database provider — override in tests
final databaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('Provide AppDatabase at app root');
});

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (_) => const FlutterSecureStorage(),
);

final localAuthDataSourceProvider = Provider<LocalAuthDataSource>(
  (ref) => LocalAuthDataSource(ref.watch(databaseProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(localAuthDataSourceProvider),
    ref.watch(secureStorageProvider),
  ),
);

// Active session
class SessionState {
  final User? user;
  SessionState({this.user});
  bool get isLoggedIn => user != null;
  String get role => user?.role ?? '';
  bool get isOwner => role == 'owner';
  bool get isManager => role == 'manager' || role == 'owner';
  bool get isCashier => true; // all roles can use POS

  UserPermissions get permissions {
    if (isOwner) return UserPermissions.forOwner();
    return UserPermissions.fromJson(user?.permissions);
  }
}

final sessionProvider = StateProvider<SessionState>((_) => SessionState());

final deviceUsersProvider = FutureProvider.family<List<User>, String>(
  (ref, shopId) => ref.watch(authRepositoryProvider).getDeviceUsers(),
);
