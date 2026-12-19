import 'package:backoffice_web/app.dart';
import 'package:backoffice_web/features/auth/staff_session.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaba_core/kaba_core.dart';

void main() {
  testWidgets('Super Admin voit les 5 zones, l’admin de zone une seule', (tester) async {
    tester.view.physicalSize = const Size(1400, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [kabaGatewayProvider.overrideWithValue(MemoryKabaGateway())],
        child: const KabaBackofficeApp(),
      ),
    );
    await _login(tester, '90000001');
    expect(find.textContaining('LOM-CEN'), findsWidgets);
    expect(find.textContaining('LOM-TOK'), findsWidgets);
    expect(find.textContaining('LOM-BEZ'), findsWidgets);
    expect(find.textContaining('LOM-AGO'), findsWidgets);
    expect(find.textContaining('LOM-ADI'), findsWidgets);
    expect(find.text('Vue consolidée'), findsOneWidget);

    await tester.tap(find.text('Déconnexion'));
    await tester.pumpAndSettle();
    await _login(tester, '90000012');
    expect(find.text('Ma zone'), findsOneWidget);
    expect(find.textContaining('LOM-TOK'), findsWidgets);
    expect(find.textContaining('LOM-ADI'), findsNothing);
    expect(find.textContaining('cloisonnement'), findsOneWidget);
  });
}

Future<void> _login(WidgetTester tester, String phone) async {
  await tester.enterText(find.byType(TextField), phone);
  await tester.tap(find.byKey(const Key('staff-continue')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('kaba-otp-input')), DevOtp.code);
  await tester.tap(find.byKey(const Key('staff-continue')));
  await tester.pumpAndSettle();
}
