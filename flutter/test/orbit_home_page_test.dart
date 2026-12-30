import 'package:flutter/material.dart';
import 'package:flutter_hbb/desktop/pages/orbit_home_page.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the support screen shows the ID and calls the technician area',
      (tester) async {
    var technician = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: OrbitHomePage(
          logo: const SizedBox(),
          id: '123 456 789',
          status: const SizedBox(),
          cards: const [],
          onCopy: () {},
          onWhatsApp: () {},
          onTechnician: () => technician++,
          onSettings: () {},
        ),
      ),
    ));
    expect(find.text('123 456 789'), findsOneWidget);
    await tester.tap(find.text('Área do técnico'));
    expect(technician, 1);
  });

  test('the WhatsApp message carries the ID', () {
    expect(orbitWhatsAppUri('123 456 789').queryParameters['text'],
        'Olá, preciso de suporte. Meu ID é 123 456 789');
  });
}
