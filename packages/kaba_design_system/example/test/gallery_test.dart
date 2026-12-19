import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaba_design_system/kaba_design_system.dart';
import 'package:kaba_design_system_example/main.dart';

void main() {
  testWidgets('la vitrine affiche la charte', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const KabaGalleryApp());
    expect(find.text('Charte Lomé Urban Courier'), findsOneWidget);
    expect(find.text('Confirmer la course'), findsOneWidget);
    expect(find.byType(KabaOtpField), findsOneWidget);
    expect(find.text('1\u00A0750\u00A0FCFA'), findsOneWidget);
  });
}
