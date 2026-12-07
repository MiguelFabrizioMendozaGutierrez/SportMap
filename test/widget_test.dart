import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sportmap/views/auth_page.dart';

void main() {
  testWidgets('Splash muestra la identidad SportMap', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashPage()));
    expect(find.text('SPORTMAP'), findsOneWidget);
    expect(find.text('Encuentra tu próxima cancha'), findsOneWidget);
  });
}
