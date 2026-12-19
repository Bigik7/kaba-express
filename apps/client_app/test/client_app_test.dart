import 'package:client_app/app.dart';
import 'package:client_app/features/auth/session_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaba_core/kaba_core.dart';

void main() {
  testWidgets('parcours bienvenue, inscription et OTP', (tester) async {
    tester.view.physicalSize = const Size(420, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [kabaGatewayProvider.overrideWithValue(MemoryKabaGateway())],
        child: const KabaClientApp(),
      ),
    );
    expect(find.textContaining('partenaires certifiés'), findsWidgets);
    expect(find.textContaining('100%'), findsNothing);
    expect(find.textContaining('sous-traitance'), findsNothing);
    expect(find.text('Commencer'), findsOneWidget);

    await tester.tap(find.byKey(const Key('welcome-start')));
    await tester.pumpAndSettle();
    expect(find.text('Créer un compte'), findsWidgets);

    await tester.enterText(find.byType(TextField).at(0), 'Ama Mensah');
    await tester.enterText(find.byType(TextField).at(1), '90999001');
    await tester.tap(find.byKey(const Key('continue-auth')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('kaba-otp-input')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('kaba-otp-input')), DevOtp.code);
    await tester.pumpAndSettle();

    expect(find.textContaining('Bonjour, Ama'), findsOneWidget);
    expect(find.text('Un colis à envoyer ?'), findsOneWidget);
    expect(find.text('Accueil'), findsOneWidget);
    expect(find.text('Courses'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('vehicle-moto')));
    await tester.tap(find.byKey(const Key('vehicle-moto')));
    await tester.pumpAndSettle();
    expect(find.text('Nouvelle course'), findsOneWidget);
    expect(find.textContaining('Commander'), findsOneWidget);
    expect(find.textContaining('3 013'), findsNothing);

    await tester.tap(find.byKey(const Key('order-ride')));
    await tester.pumpAndSettle();
    expect(find.text('EN DIRECT'), findsOneWidget);
    expect(find.text('Code QR de pick-up'), findsOneWidget);
    expect(find.text('Recherche'), findsWidgets);
  });
}
