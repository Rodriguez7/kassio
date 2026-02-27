# Kassio Splash & Onboarding — Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Rename the app to Kassio, add an animated splash screen that routes intelligently, a 3-slide premium dark onboarding, and a post-registration shop setup wizard.

**Architecture:** New `lib/features/onboarding/` feature module. Splash is the GoRouter `initialLocation` and acts as the entry-point router. A `KassioPrefs` helper (thin wrapper over `shared_preferences`) stores first-run flags. All dark-theme screens declare their own scaffold background — no global theme change. Illustrations are pure `CustomPaint`.

**Tech Stack:** Flutter/Dart, Riverpod 2.x, go_router v14, shared_preferences, CustomPaint (no Lottie/Rive).

**Design reference:** `docs/plans/2026-02-27-kassio-splash-onboarding-design.md`

---

## Codebase orientation

Key files:
- `lib/app.dart` — `KayPosApp`, app title, theme
- `lib/core/constants/app_router.dart` — GoRouter, `initialLocation`
- `lib/features/auth/ui/user_select_screen.dart` — login screen (AppBar title "Kay POS")
- `lib/features/auth/ui/pin_setup_screen.dart` — collects PIN + currency, calls `createOwner`, routes to `/login`
- `lib/features/auth/repository/auth_repository.dart` — `createOwner()` creates shop with `name: name` (owner's personal name)
- `lib/features/auth/data/local_auth_data_source.dart` — `createShop()`, `getShopById()`
- `lib/features/pos/ui/pos_screen.dart` — AppBar title "Duka POS"
- `lib/features/receipt/services/printer_service.dart` — "Powered by Duka" receipt footer
- `android/app/src/main/AndroidManifest.xml` — `android:label="Duka"`

Color constants for dark screens (use inline, no ThemeData):
```dart
const _bgDeep    = Color(0xFF0D0D1A);
const _bgSurface = Color(0xFF1A1A2E);
const _gold      = Color(0xFFF5A623);
const _textSec   = Color(0xFFA0A0C0);
```

---

## Task 1: App rename to Kassio

**Files:**
- Modify: `android/app/src/main/AndroidManifest.xml`
- Modify: `lib/app.dart`
- Modify: `lib/features/auth/ui/user_select_screen.dart`
- Modify: `lib/features/pos/ui/pos_screen.dart`
- Modify: `lib/features/receipt/services/printer_service.dart`

No tests needed — these are string literal changes.

**Step 1: Update AndroidManifest label**

In `android/app/src/main/AndroidManifest.xml`, change:
```xml
android:label="Duka"
```
→
```xml
android:label="Kassio"
```

**Step 2: Update app.dart**

In `lib/app.dart`, change `title: 'Kay POS'` → `title: 'Kassio'`.

**Step 3: Update UserSelectScreen AppBar**

In `lib/features/auth/ui/user_select_screen.dart`, change:
```dart
appBar: AppBar(title: const Text('Kay POS')),
```
→
```dart
appBar: AppBar(title: const Text('Kassio')),
```

**Step 4: Update PosScreen AppBar**

In `lib/features/pos/ui/pos_screen.dart`, change `'Duka POS'` → `'Kassio'`.

**Step 5: Update receipt footer**

In `lib/features/receipt/services/printer_service.dart`, find and replace both the comment and the string:
```dart
// 16. "Powered by Duka" — italic (underline used as closest available), centred
bytes += gen.text(
  'Powered by Duka',
```
→
```dart
// 16. "Powered by Kassio" — underline used as italic substitute, centred
bytes += gen.text(
  'Powered by Kassio',
```

**Step 6: Verify tests still pass**

```bash
flutter test
```
Expected: all tests pass (no logic changes).

**Step 7: Commit**

```bash
git add android/app/src/main/AndroidManifest.xml lib/app.dart \
  lib/features/auth/ui/user_select_screen.dart \
  lib/features/pos/ui/pos_screen.dart \
  lib/features/receipt/services/printer_service.dart
git commit -m "feat: rename app to Kassio"
```

---

## Task 2: Add shared_preferences + KassioPrefs helper

**Files:**
- Modify: `pubspec.yaml`
- Create: `lib/core/utils/kassio_prefs.dart`
- Create: `test/core/utils/kassio_prefs_test.dart`

**Step 1: Add dependency**

In `pubspec.yaml`, under `dependencies:`, after `flutter_riverpod`:
```yaml
shared_preferences: ^2.3.0
```

Run: `flutter pub get`

**Step 2: Write the failing test**

Create `test/core/utils/kassio_prefs_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kay_pos/core/utils/kassio_prefs.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('onboardingShown defaults to false', () async {
    expect(await KassioPrefs.isOnboardingShown(), false);
  });

  test('setOnboardingShown makes isOnboardingShown return true', () async {
    await KassioPrefs.setOnboardingShown();
    expect(await KassioPrefs.isOnboardingShown(), true);
  });

  test('shopSetupDone defaults to false', () async {
    expect(await KassioPrefs.isShopSetupDone(), false);
  });

  test('setShopSetupDone makes isShopSetupDone return true', () async {
    await KassioPrefs.setShopSetupDone();
    expect(await KassioPrefs.isShopSetupDone(), true);
  });
}
```

**Step 3: Run test to verify it fails**

```bash
flutter test test/core/utils/kassio_prefs_test.dart
```
Expected: compile error — `KassioPrefs` not found.

**Step 4: Implement KassioPrefs**

Create `lib/core/utils/kassio_prefs.dart`:
```dart
import 'package:shared_preferences/shared_preferences.dart';

class KassioPrefs {
  static const _onboardingKey = 'onboarding_shown';
  static const _shopSetupKey  = 'shop_setup_done';

  static Future<bool> isOnboardingShown() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  static Future<void> setOnboardingShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }

  static Future<bool> isShopSetupDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_shopSetupKey) ?? false;
  }

  static Future<void> setShopSetupDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_shopSetupKey, true);
  }
}
```

**Step 5: Run tests to verify they pass**

```bash
flutter test test/core/utils/kassio_prefs_test.dart
```
Expected: 4 tests pass.

**Step 6: Commit**

```bash
git add pubspec.yaml pubspec.lock lib/core/utils/kassio_prefs.dart \
  test/core/utils/kassio_prefs_test.dart
git commit -m "feat: add KassioPrefs helper (shared_preferences)"
```

---

## Task 3: KassioLogoMark widget

**Files:**
- Create: `lib/shared/widgets/kassio_logo.dart`
- Create: `test/shared/widgets/kassio_logo_test.dart`

The logo is a gold diamond (◆) above "KASSIO" in bold white, with an optional tagline. Built entirely with `CustomPaint` + `Text`.

**Step 1: Write the failing test**

Create `test/shared/widgets/kassio_logo_test.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/shared/widgets/kassio_logo.dart';

void main() {
  testWidgets('KassioLogoMark renders without error', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Center(child: KassioLogoMark()))),
    );
    expect(find.byType(KassioLogoMark), findsOneWidget);
  });

  testWidgets('KassioLogoMark shows tagline when showTagline is true', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: KassioLogoMark(showTagline: true))),
      ),
    );
    expect(find.text('Votre caisse, réinventée'), findsOneWidget);
  });

  testWidgets('KassioLogoMark hides tagline by default', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Center(child: KassioLogoMark()))),
    );
    expect(find.text('Votre caisse, réinventée'), findsNothing);
  });
}
```

**Step 2: Run test to verify it fails**

```bash
flutter test test/shared/widgets/kassio_logo_test.dart
```
Expected: compile error — `KassioLogoMark` not found.

**Step 3: Implement KassioLogoMark**

Create `lib/shared/widgets/kassio_logo.dart`:
```dart
import 'package:flutter/material.dart';
import 'dart:math' as math;

class KassioLogoMark extends StatelessWidget {
  final double size;
  final bool showTagline;

  const KassioLogoMark({super.key, this.size = 64, this.showTagline = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size(size, size),
          painter: _DiamondPainter(),
        ),
        const SizedBox(height: 12),
        Text(
          'KASSIO',
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.45,
            fontWeight: FontWeight.w900,
            letterSpacing: size * 0.12,
          ),
        ),
        if (showTagline) ...[
          const SizedBox(height: 8),
          const Text(
            'Votre caisse, réinventée',
            style: TextStyle(
              color: Color(0xFFF5A623),
              fontSize: 13,
              fontStyle: FontStyle.italic,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ],
    );
  }
}

class _DiamondPainter extends CustomPainter {
  static const _gold = Color(0xFFF5A623);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _gold
      ..style = PaintingStyle.fill;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final r  = size.width * 0.42;

    // Rotate 45° diamond
    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(math.pi / 4);
    final rect = Rect.fromCenter(center: Offset.zero, width: r * 1.4, height: r * 1.4);
    final rr   = RRect.fromRectAndRadius(rect, const Radius.circular(6));
    canvas.drawRRect(rr, paint);
    canvas.restore();

    // Inner "K" cut-out using white
    final kPaint = Paint()
      ..color = const Color(0xFF0D0D1A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.08
      ..strokeCap = StrokeCap.round;

    final path = Path()
      // Vertical bar of K
      ..moveTo(cx - r * 0.18, cy - r * 0.38)
      ..lineTo(cx - r * 0.18, cy + r * 0.38)
      // Top diagonal of K
      ..moveTo(cx - r * 0.18, cy)
      ..lineTo(cx + r * 0.28, cy - r * 0.38)
      // Bottom diagonal of K
      ..moveTo(cx - r * 0.18, cy)
      ..lineTo(cx + r * 0.28, cy + r * 0.38);

    canvas.drawPath(path, kPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
```

**Step 4: Run tests to verify they pass**

```bash
flutter test test/shared/widgets/kassio_logo_test.dart
```
Expected: 3 tests pass.

**Step 5: Commit**

```bash
git add lib/shared/widgets/kassio_logo.dart \
  test/shared/widgets/kassio_logo_test.dart
git commit -m "feat: KassioLogoMark widget (CustomPaint diamond + K)"
```

---

## Task 4: SplashScreen

**Files:**
- Create: `lib/features/onboarding/ui/splash_screen.dart`

No pure logic to unit-test (animation + routing). Widget test is impractical without mocking GoRouter + DB. Test manually on device.

**Step 1: Create the splash screen**

Create `lib/features/onboarding/ui/splash_screen.dart`:
```dart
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
    with TickerProviderStateMixin {
  static const _bgDeep = Color(0xFF0D0D1A);

  late final AnimationController _ctrl;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<double> _textOpacity;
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
    _textOpacity = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.07, 0.36, curve: Curves.easeOut),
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
```

Note: `KassioLogoMark` with `showTagline: false` renders the diamond + "KASSIO" text. The tagline is animated separately here for independent timing.

**Step 2: Commit**

```bash
git add lib/features/onboarding/ui/splash_screen.dart
git commit -m "feat: SplashScreen — animated logo, routes to onboarding or login"
```

---

## Task 5: OnboardingScreen (3 slides + illustrations)

**Files:**
- Create: `lib/features/onboarding/ui/onboarding_screen.dart`

**Step 1: Create the onboarding screen**

Create `lib/features/onboarding/ui/onboarding_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/kassio_prefs.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _bgDeep = Color(0xFF0D0D1A);
  static const _gold   = Color(0xFFF5A623);
  static const _textSec = Color(0xFFA0A0C0);

  final _pageCtrl = PageController();
  int _page = 0;

  static const _slides = [
    _Slide(
      headline: 'Vendez en secondes',
      body: 'Enregistrez chaque vente rapidement, même hors ligne.',
      illustration: _IllustrationType.receipt,
    ),
    _Slide(
      headline: 'Stock toujours à jour',
      body: "Suivez vos produits en temps réel. Alerte automatique quand le stock est bas.",
      illustration: _IllustrationType.shelves,
    ),
    _Slide(
      headline: 'Reçus et rapports',
      body: "Consultez votre chiffre d'affaires du jour. Imprimez des reçus Bluetooth en un tap.",
      illustration: _IllustrationType.chart,
    ),
  ];

  void _next() {
    if (_page < 2) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    await KassioPrefs.setOnboardingShown();
    if (!mounted) return;
    context.go('/register/email');
  }

  Future<void> _skip() async {
    await KassioPrefs.setOnboardingShown();
    if (!mounted) return;
    context.go('/login');
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDeep,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button row
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _skip,
                child: const Text('Ignorer', style: TextStyle(color: _gold)),
              ),
            ),

            // Slides
            Expanded(
              child: PageView.builder(
                controller: _pageCtrl,
                onPageChanged: (i) => setState(() => _page = i),
                itemCount: _slides.length,
                itemBuilder: (_, i) => _SlideView(slide: _slides[i]),
              ),
            ),

            // Dots + CTA row
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(3, (i) => _Dot(active: i == _page)),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _gold,
                      foregroundColor: Colors.black,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                    ),
                    onPressed: _next,
                    child: Text(
                      _page < 2 ? 'Suivant →' : 'Commencer',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Data ─────────────────────────────────────────────────────────────────────

enum _IllustrationType { receipt, shelves, chart }

class _Slide {
  final String headline;
  final String body;
  final _IllustrationType illustration;
  const _Slide({required this.headline, required this.body, required this.illustration});
}

// ── Slide widget ──────────────────────────────────────────────────────────────

class _SlideView extends StatelessWidget {
  final _Slide slide;
  const _SlideView({super.key, required this.slide});

  static const _gold   = Color(0xFFF5A623);
  static const _textSec = Color(0xFFA0A0C0);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const Spacer(),
          SizedBox(
            width: 200,
            height: 200,
            child: CustomPaint(
              painter: _IllustrationPainter(slide.illustration),
            ),
          ),
          const Spacer(),
          Text(
            slide.headline,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.left,
          ),
          const SizedBox(height: 8),
          Container(width: 40, height: 3, color: _gold),
          const SizedBox(height: 16),
          Text(
            slide.body,
            style: const TextStyle(color: _textSec, fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

// ── Dot indicator ─────────────────────────────────────────────────────────────

class _Dot extends StatelessWidget {
  final bool active;
  const _Dot({required this.active});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(right: 6),
      width: active ? 20 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: active ? const Color(0xFFF5A623) : const Color(0xFF3A3A5C),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

// ── Illustrations (CustomPaint) ───────────────────────────────────────────────

class _IllustrationPainter extends CustomPainter {
  final _IllustrationType type;
  const _IllustrationPainter(this.type);

  static const _gold = Color(0xFFF5A623);
  static const _goldFaint = Color(0x33F5A623);

  @override
  void paint(Canvas canvas, Size size) {
    switch (type) {
      case _IllustrationType.receipt: _drawReceipt(canvas, size);
      case _IllustrationType.shelves: _drawShelves(canvas, size);
      case _IllustrationType.chart:   _drawChart(canvas, size);
    }
  }

  void _drawReceipt(Canvas canvas, Size size) {
    final fill   = Paint()..color = _goldFaint..style = PaintingStyle.fill;
    final stroke = Paint()..color = _gold..style = PaintingStyle.stroke..strokeWidth = 3;
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Receipt body
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy - 10), width: 90, height: 120),
      const Radius.circular(8),
    );
    canvas.drawRRect(rect, fill);
    canvas.drawRRect(rect, stroke);

    // Lines on receipt
    final linePaint = Paint()..color = _gold..strokeWidth = 2..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      canvas.drawLine(
        Offset(cx - 28, cy - 30 + i * 18.0),
        Offset(cx + 28, cy - 30 + i * 18.0),
        linePaint,
      );
    }

    // Checkmark circle below
    canvas.drawCircle(Offset(cx, cy + 72), 22, Paint()..color = _goldFaint);
    canvas.drawCircle(Offset(cx, cy + 72), 22, stroke..strokeWidth = 3);
    final checkPath = Path()
      ..moveTo(cx - 10, cy + 72)
      ..lineTo(cx - 2,  cy + 80)
      ..lineTo(cx + 12, cy + 62);
    canvas.drawPath(checkPath, linePaint..strokeWidth = 3);
  }

  void _drawShelves(Canvas canvas, Size size) {
    final shelfPaint = Paint()..color = _gold..style = PaintingStyle.fill;
    final boxPaint   = Paint()..color = _goldFaint..style = PaintingStyle.fill;
    final strokeP    = Paint()..color = _gold..style = PaintingStyle.stroke..strokeWidth = 2;
    final cx = size.width / 2;

    for (var row = 0; row < 3; row++) {
      final y = 40.0 + row * 52;
      // Shelf plank
      canvas.drawRect(Rect.fromLTWH(cx - 65, y + 28, 130, 6), shelfPaint);
      // Boxes on shelf
      for (var col = 0; col < 3; col++) {
        final bx = cx - 50 + col * 44.0;
        final box = RRect.fromRectAndRadius(
          Rect.fromLTWH(bx, y, 36, 28),
          const Radius.circular(4),
        );
        canvas.drawRRect(box, boxPaint);
        canvas.drawRRect(box, strokeP);
      }
    }

    // Pulse dot (top right)
    canvas.drawCircle(Offset(cx + 58, 36), 10, Paint()..color = _goldFaint);
    canvas.drawCircle(Offset(cx + 58, 36), 6,  Paint()..color = _gold);
  }

  void _drawChart(Canvas canvas, Size size) {
    final barPaint  = Paint()..color = _gold..style = PaintingStyle.fill;
    final faintPaint = Paint()..color = _goldFaint..style = PaintingStyle.fill;
    final cx = size.width / 2;
    final baseline = size.height * 0.75;
    final barW = 28.0;

    // Baseline
    canvas.drawRect(
      Rect.fromLTWH(cx - 75, baseline, 150, 3),
      Paint()..color = _gold,
    );

    // 4 bars of increasing height
    final heights = [40.0, 65.0, 90.0, 115.0];
    for (var i = 0; i < 4; i++) {
      final bx = cx - 60 + i * 40.0;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(bx, baseline - heights[i], barW, heights[i]),
        const Radius.circular(4),
      );
      canvas.drawRRect(rect, i == 3 ? barPaint : faintPaint);
    }

    // Arrow up on last bar
    final arrowPaint = Paint()
      ..color = const Color(0xFF0D0D1A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final topX = cx - 60 + 3 * 40.0 + barW / 2;
    final topY = baseline - heights[3];
    final arrowPath = Path()
      ..moveTo(topX, topY + 20)
      ..lineTo(topX, topY + 5)
      ..moveTo(topX - 7, topY + 12)
      ..lineTo(topX, topY + 4)
      ..lineTo(topX + 7, topY + 12);
    canvas.drawPath(arrowPath, arrowPaint);
  }

  @override
  bool shouldRepaint(covariant _IllustrationPainter old) => old.type != type;
}
```

**Step 2: Commit**

```bash
git add lib/features/onboarding/ui/onboarding_screen.dart
git commit -m "feat: OnboardingScreen — 3 dark slides with gold CustomPaint illustrations"
```

---

## Task 6: updateShopName in data layer + ShopSetupScreen

**Files:**
- Modify: `lib/features/auth/data/local_auth_data_source.dart`
- Modify: `lib/features/auth/repository/auth_repository.dart`
- Create: `lib/features/onboarding/ui/shop_setup_screen.dart`
- Create: `test/features/auth/update_shop_name_test.dart`

**Step 1: Write the failing test**

Create `test/features/auth/update_shop_name_test.dart`:
```dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/database/app_database.dart';
import 'package:kay_pos/features/auth/data/local_auth_data_source.dart';

void main() {
  late AppDatabase db;
  late LocalAuthDataSource ds;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    ds = LocalAuthDataSource(db);
  });
  tearDown(() => db.close());

  test('updateShopName persists new name', () async {
    const shopId = 'shop-1';
    // Insert a minimal shop row
    await ds.createShop(shopId: shopId, name: 'Old Name', ownerId: 'u1', currency: 'USD');
    await ds.updateShopName(shopId, 'Boutique Mama Marie');
    final shop = await ds.getShopById(shopId);
    expect(shop?.name, 'Boutique Mama Marie');
  });
}
```

**Step 2: Run test to verify it fails**

```bash
flutter test test/features/auth/update_shop_name_test.dart
```
Expected: compile error — `updateShopName` not found.

**Step 3: Add updateShopName to LocalAuthDataSource**

In `lib/features/auth/data/local_auth_data_source.dart`, add after `saveReceiptTemplate`:
```dart
Future<void> updateShopName(String shopId, String name) =>
    (_db.update(_db.shops)..where((s) => s.id.equals(shopId)))
        .write(ShopsCompanion(name: Value(name)));
```

**Step 4: Add updateShopName to AuthRepository**

In `lib/features/auth/repository/auth_repository.dart`, add after `saveReceiptTemplate`:
```dart
Future<void> updateShopName(String shopId, String name) =>
    _local.updateShopName(shopId, name);
```

**Step 5: Run test to verify it passes**

```bash
flutter test test/features/auth/update_shop_name_test.dart
```
Expected: 1 test passes.

**Step 6: Create ShopSetupScreen**

Create `lib/features/onboarding/ui/shop_setup_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/kassio_prefs.dart';
import '../../../features/auth/providers/auth_providers.dart';

class ShopSetupScreen extends ConsumerStatefulWidget {
  const ShopSetupScreen({super.key});

  @override
  ConsumerState<ShopSetupScreen> createState() => _ShopSetupScreenState();
}

class _ShopSetupScreenState extends ConsumerState<ShopSetupScreen> {
  static const _bgDeep  = Color(0xFF0D0D1A);
  static const _bgSurface = Color(0xFF1A1A2E);
  static const _gold    = Color(0xFFF5A623);
  static const _textSec = Color(0xFFA0A0C0);

  final _nameCtrl = TextEditingController();
  int _step = 0;  // 0 = shop name, 1 = currency
  String _currency = 'CDF';
  bool _saving = false;

  static const _currencies = [
    ('CDF', 'Franc congolais (CDF)'),
    ('USD', 'Dollar américain (USD)'),
    ('EUR', 'Euro (EUR)'),
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_nameCtrl.text.trim().isEmpty) return;
    setState(() => _step = 1);
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    try {
      final session = ref.read(sessionProvider);
      final shopId = session.user?.shopId;
      if (shopId != null) {
        await ref.read(authRepositoryProvider).updateShopName(shopId, _nameCtrl.text.trim());
      }
      await KassioPrefs.setShopSetupDone();
      if (mounted) context.go('/login');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDeep,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress bar
              LinearProgressIndicator(
                value: _step == 0 ? 0.5 : 1.0,
                backgroundColor: _bgSurface,
                valueColor: const AlwaysStoppedAnimation<Color>(_gold),
                minHeight: 4,
                borderRadius: BorderRadius.circular(2),
              ),
              const SizedBox(height: 48),

              if (_step == 0) ..._buildNameStep()
              else ..._buildCurrencyStep(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildNameStep() => [
    const Text('Bienvenue sur Kassio 👋',
        style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    const Text("Comment s'appelle votre boutique ?",
        style: TextStyle(color: Color(0xFFA0A0C0), fontSize: 16)),
    const SizedBox(height: 32),
    TextField(
      controller: _nameCtrl,
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: 'Ex: Boutique Mama Marie',
        hintStyle: const TextStyle(color: Color(0xFF3A3A5C)),
        filled: true,
        fillColor: const Color(0xFF1A1A2E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFF5A623), width: 1.5),
        ),
      ),
    ),
    const Spacer(),
    Align(
      alignment: Alignment.centerRight,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _gold,
          foregroundColor: Colors.black,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
        ),
        onPressed: _nameCtrl.text.trim().isEmpty ? null : _next,
        child: const Text('Suivant →', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    ),
  ];

  List<Widget> _buildCurrencyStep() => [
    const Text('Quelle est votre devise ?',
        style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    const Text('Vous pourrez la changer plus tard dans les paramètres.',
        style: TextStyle(color: Color(0xFFA0A0C0), fontSize: 15)),
    const SizedBox(height: 32),
    ..._currencies.map((c) => RadioListTile<String>(
          value: c.$1,
          groupValue: _currency,
          onChanged: (v) => setState(() => _currency = v!),
          title: Text(c.$2, style: const TextStyle(color: Colors.white)),
          activeColor: _gold,
          contentPadding: EdgeInsets.zero,
        )),
    const Spacer(),
    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton(
          onPressed: () => setState(() => _step = 0),
          child: const Text('← Retour', style: TextStyle(color: Color(0xFFA0A0C0))),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _gold,
            foregroundColor: Colors.black,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
          ),
          onPressed: _saving ? null : _finish,
          child: _saving
              ? const SizedBox(width: 18, height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
              : const Text('Terminer', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    ),
  ];
}
```

**Step 7: Run all tests**

```bash
flutter test
```
Expected: all tests pass.

**Step 8: Commit**

```bash
git add lib/features/auth/data/local_auth_data_source.dart \
  lib/features/auth/repository/auth_repository.dart \
  lib/features/onboarding/ui/shop_setup_screen.dart \
  test/features/auth/update_shop_name_test.dart
git commit -m "feat: updateShopName data layer + ShopSetupScreen (name + currency wizard)"
```

---

## Task 7: Wire routing + PinSetupScreen redirect

**Files:**
- Modify: `lib/core/constants/app_router.dart`
- Modify: `lib/features/auth/ui/pin_setup_screen.dart`

**Step 1: Add routes to GoRouter**

In `lib/core/constants/app_router.dart`:

1. Add imports:
```dart
import '../../features/onboarding/ui/splash_screen.dart';
import '../../features/onboarding/ui/onboarding_screen.dart';
import '../../features/onboarding/ui/shop_setup_screen.dart';
```

2. Change `initialLocation: '/login'` → `initialLocation: '/splash'`

3. Add three routes **before** the existing routes list:
```dart
GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
GoRoute(path: '/setup/shop', builder: (_, __) => const ShopSetupScreen()),
```

**Step 2: Update PinSetupScreen to route to ShopSetupScreen on first run**

In `lib/features/auth/ui/pin_setup_screen.dart`, in `_submit()`, replace:
```dart
if (mounted) context.go('/login');
```
with:
```dart
if (mounted) {
  final done = await KassioPrefs.isShopSetupDone();
  if (!mounted) return;
  context.go(done ? '/login' : '/setup/shop');
}
```

Also add the import at the top:
```dart
import '../../../core/utils/kassio_prefs.dart';
```

**Step 3: Run all tests**

```bash
flutter test
```
Expected: all tests pass.

**Step 4: Manual smoke test**

Run the app on a device or emulator:
1. Fresh install → splash → onboarding (3 slides, swipeable) → "Commencer" → register → PIN setup → shop setup wizard → login screen
2. Tap "Ignorer" on onboarding → login screen
3. Kill + reopen app → splash → login screen (no onboarding again)

**Step 5: Commit**

```bash
git add lib/core/constants/app_router.dart \
  lib/features/auth/ui/pin_setup_screen.dart
git commit -m "feat: wire splash/onboarding/shop-setup routes — Kassio first-run flow complete"
```

---

## Done

All 7 tasks complete. Run final test suite:

```bash
flutter test
```

The complete first-run flow:
```
Launch → Splash (2.1s animated K logo)
       → Onboarding (3 dark slides, swipeable, gold CTAs)
       → Register (existing email + pin screens)
       → ShopSetup (name your boutique + pick currency)
       → Login
```

Returning users go: `Launch → Splash → Login` (no onboarding).
