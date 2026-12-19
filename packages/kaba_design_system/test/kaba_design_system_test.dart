import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaba_design_system/kaba_design_system.dart';

void main() {
  test('les jetons reprennent la charte', () {
    expect(KabaColors.primary, const Color(0xFFB02F00));
    expect(KabaColors.primaryContainer, const Color(0xFFFF5722));
    expect(KabaColors.action, const Color(0xFFFF5722));
    expect(KabaColors.secondary, const Color(0xFF006C49));
    expect(KabaColors.surface, const Color(0xFFF9F9FF));
    expect(KabaColors.onSurface, const Color(0xFF111C2D));
    expect(KabaSpacing.md, 16);
    expect(KabaSpacing.buttonPrimary, 52);
    expect(KabaRadii.lg, 24);
    expect(KabaRadii.md, 16);
    expect(KabaRadii.header, 36);
    expect(KabaColors.pastelPeach, const Color(0xFFFFE6DC));
    expect(KabaColors.primary, const Color(0xFFB02F00));
    expect(KabaRadii.full, 9999);
    expect(KabaPrice.format(1750), '1\u00A0750\u00A0FCFA');
    expect(KabaPrice.format(500), '500\u00A0FCFA');
  });

  testWidgets('bouton primaire 52 px', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KabaTheme.light(),
        home: Scaffold(
          body: KabaButton.primary(label: 'Commencer', onPressed: () {}),
        ),
      ),
    );
    expect(find.text('Commencer'), findsOneWidget);
    expect(tester.getSize(find.byType(KabaButton)).height, 52);
  });

  testWidgets('boutons secondaire et outline', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              KabaButton.secondary(label: 'Appeler', onPressed: () {}),
              KabaButton.outline(label: 'Modifier', onPressed: () {}),
            ],
          ),
        ),
      ),
    );
    expect(tester.getSize(find.widgetWithText(KabaButton, 'Appeler')).height, 48);
    expect(find.text('Modifier'), findsOneWidget);
  });

  testWidgets('champ OTP à 6 chiffres', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: KabaOtpField())),
    );
    await tester.enterText(find.byKey(const Key('kaba-otp-input')), '123456');
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('7'), findsNothing);
  });

  testWidgets('badges, zone, GPS et prix', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              KabaStatusBadge(kind: KabaDeliveryBadge.enRoute),
              KabaStatusBadge(kind: KabaDeliveryBadge.livre),
              KabaZoneBadge(code: 'LOM-TOK', name: 'Tokoin / Hédzranawoé'),
              KabaGpsIndicator(sharing: true),
              KabaPrice(1750),
            ],
          ),
        ),
      ),
    );
    expect(find.text('En route'), findsOneWidget);
    expect(find.text('Livré'), findsOneWidget);
    expect(find.textContaining('LOM-TOK'), findsOneWidget);
    expect(find.text('Position partagée'), findsOneWidget);
    expect(find.text('1\u00A0750\u00A0FCFA'), findsOneWidget);
  });
}
