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
