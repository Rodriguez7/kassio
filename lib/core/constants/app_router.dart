import 'package:go_router/go_router.dart';
import '../../features/auth/ui/user_select_screen.dart';
import '../../features/auth/ui/pin_entry_screen.dart';
import '../../features/auth/ui/phone_entry_screen.dart';
import '../../features/auth/ui/otp_verify_screen.dart';
import '../../features/auth/ui/pin_setup_screen.dart';
import '../../features/pos/ui/pos_screen.dart';
import '../../features/inventory/ui/inventory_screen.dart';
import '../../features/reports/ui/daily_summary_screen.dart';
import '../../shared/widgets/main_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
  redirect: (_, state) => state.uri.path == '/' ? '/login' : null,
  routes: [
    GoRoute(path: '/login', builder: (_, __) => const UserSelectScreen()),
    GoRoute(
        path: '/pin-entry/:userId',
        builder: (ctx, state) =>
            PinEntryScreen(userId: state.pathParameters['userId']!)),
    GoRoute(path: '/register/email', builder: (_, __) => const PhoneEntryScreen()),
    GoRoute(
        path: '/register/otp',
        builder: (_, state) =>
            OtpVerifyScreen(email: state.extra as String)),
    GoRoute(
        path: '/register/pin-setup',
        builder: (_, state) =>
            PinSetupScreen(email: state.extra as String)),
    ShellRoute(
      builder: (_, __, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/pos', builder: (_, __) => const PosScreen()),
        GoRoute(path: '/inventory', builder: (_, __) => const InventoryScreen()),
        GoRoute(path: '/reports', builder: (_, __) => const DailySummaryScreen()),
      ],
    ),
  ],
);
