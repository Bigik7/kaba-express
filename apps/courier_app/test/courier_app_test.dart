import 'package:courier_app/app.dart';
import 'package:courier_app/features/auth/courier_session.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaba_core/kaba_core.dart';

void main() {
  testWidgets('connexion salarié et prise de service', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [kabaGatewayProvider.overrideWithValue(MemoryKabaGateway())],
        child: const KabaCourierApp(),
      ),
    );
    await tester.enterText(find.byType(TextField), '90100001');
    await tester.tap(find.byKey(const Key('courier-continue')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('kaba-otp-input')), DevOtp.code);
    await tester.tap(find.byKey(const Key('courier-continue')));
    await tester.pumpAndSettle();

    expect(find.text('Zone d’attache'), findsOneWidget);
    expect(find.textContaining('LOM-TOK'), findsWidgets);
    expect(find.text('TG 4521 AB'), findsOneWidget);
    expect(find.text('Position non partagée'), findsOneWidget);

    await tester.tap(find.byKey(const Key('duty-switch')));
    await tester.pumpAndSettle();
    expect(find.text('En service'), findsOneWidget);
    expect(find.text('Position partagée'), findsOneWidget);
    expect(find.textContaining('100%'), findsNothing);
  });
}
