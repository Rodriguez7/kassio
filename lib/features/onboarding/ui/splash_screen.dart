import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../features/auth/providers/auth_providers.dart';
import '../../../core/utils/kassio_prefs.dart';
import '../../../shared/widgets/kassio_logo.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _bgDeep = Color(0xFF0D0D1A);

  late final AnimationController _ctrl;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<double> _taglineOpacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2100),
    );

    _logoOpacity = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.29, curve: Curves.easeOut),
    );
    _logoScale = Tween(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.0, 0.29, curve: Curves.easeOut),
      ),
    );
    _taglineOpacity = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.24, 0.48, curve: Curves.easeOut),
    );

    // Start animation and DB read in parallel
    _ctrl.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    // Parallel: wait for animation + DB check
    final results = await Future.wait([
      Future.delayed(const Duration(milliseconds: 2100)),
      _checkDestination(),
    ]);
    if (!mounted) return;
    context.go(results[1] as String);
  }

  Future<String> _checkDestination() async {
    final users = await ref.read(authRepositoryProvider).getDeviceUsers();
    final onboardingShown = await KassioPrefs.isOnboardingShown();
    if (users.isEmpty && !onboardingShown) return '/onboarding';
    return '/login';
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDeep,
      body: Center(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FadeTransition(
                opacity: _logoOpacity,
                child: ScaleTransition(
                  scale: _logoScale,
                  child: const KassioLogoMark(size: 72, showTagline: false),
                ),
              ),
              const SizedBox(height: 8),
              FadeTransition(
                opacity: _taglineOpacity,
                child: const Text(
                  'Votre caisse, réinventée',
                  style: TextStyle(
                    color: Color(0xFFF5A623),
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
