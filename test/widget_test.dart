// ============================================================
// Tests de base de l'application ConcoursPay
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:concours_pay/main.dart';

void main() {
  testWidgets('App démarre correctement', (WidgetTester tester) async {
    // Lance l'application
    await tester.pumpWidget(const App());
    // Vérifie que l'app se lance sans erreur
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}