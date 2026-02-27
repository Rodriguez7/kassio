import 'package:go_router/go_router.dart';
import '../../features/auth/ui/user_select_screen.dart';
import '../../features/auth/ui/pin_entry_screen.dart';
import '../../features/auth/ui/phone_entry_screen.dart';
import '../../features/auth/ui/pin_setup_screen.dart';
import '../../features/pos/ui/pos_screen.dart';
import '../../features/inventory/ui/inventory_screen.dart';
import '../../features/reports/ui/daily_summary_screen.dart';
import '../../features/categories/ui/categories_screen.dart';
import '../../features/team/ui/team_screen.dart';
import '../../features/team/ui/add_staff_screen.dart';
import '../../features/receipt/ui/receipt_settings_screen.dart';
import '../../shared/widgets/main_shell.dart';
import '../../features/onboarding/ui/splash_screen.dart';
import '../../features/onboarding/ui/onboarding_screen.dart';
import '../../features/onboarding/ui/shop_setup_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  redirect: (_, state) => state.uri.path == '/' ? '/login' : null,
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
    GoRoute(
      path: '/setup/shop',
      builder: (_, state) => ShopSetupScreen(shopId: state.extra as String? ?? ''),
    ),
    GoRoute(path: '/login', builder: (_, __) => const UserSelectScreen()),
    GoRoute(
        path: '/pin-entry/:userId',
        builder: (ctx, state) =>
            PinEntryScreen(userId: state.pathParameters['userId']!)),
    GoRoute(path: '/register/email', builder: (_, __) => const PhoneEntryScreen()),
    GoRoute(
        path: '/register/pin-setup',
        builder: (_, state) {
          final data = state.extra as Map<String, String>;
          return PinSetupScreen(name: data['name']!, email: data['email']!);
        }),
    GoRoute(path: '/categories', builder: (_, __) => const CategoriesScreen()),
    GoRoute(path: '/settings/receipt', builder: (_, __) => const ReceiptSettingsScreen()),
    GoRoute(path: '/team/add', builder: (_, __) => const AddStaffScreen()),
    GoRoute(
      path: '/team/edit/:userId',
      builder: (_, state) =>
          AddStaffScreen(editUserId: state.pathParameters['userId']),
    ),
    ShellRoute(
      builder: (_, __, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/pos', builder: (_, __) => const PosScreen()),
        GoRoute(path: '/inventory', builder: (_, __) => const InventoryScreen()),
        GoRoute(path: '/reports', builder: (_, __) => const DailySummaryScreen()),
        GoRoute(path: '/team', builder: (_, __) => const TeamScreen()),
      ],
    ),
  ],
);
