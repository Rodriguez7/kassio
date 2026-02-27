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
