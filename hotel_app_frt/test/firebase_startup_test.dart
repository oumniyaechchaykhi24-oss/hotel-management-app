import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_booking/firebase_startup.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(BuildContext context) =>
    const MaterialApp(home: Scaffold(body: Text('Accueil')));

void main() {
  testWidgets('Attend Firebase avant de créer les écrans', (tester) async {
    final gate = Completer<void>();
    await tester.pumpWidget(
      FirebaseStartup(initialize: () => gate.future, builder: _app),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Accueil'), findsNothing);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Accueil'), findsOneWidget);
  });

  testWidgets('Indique la variable manquante sans démarrer les services',
      (tester) async {
    await tester.pumpWidget(
      FirebaseStartup(
        initialize: () async => throw const MissingFirebaseKey(
          'FIREBASE_WEB_API_KEY',
        ),
        builder: _app,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('FIREBASE_WEB_API_KEY'), findsOneWidget);
    expect(find.text('Réessayer'), findsNothing);
    expect(find.text('Accueil'), findsNothing);
  });

  testWidgets('Permet une nouvelle tentative après un échec', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      FirebaseStartup(
        initialize: () async {
          if (++attempts == 1) throw Exception('Détail interne');
        },
        builder: _app,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Détail interne'), findsNothing);
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(find.text('Accueil'), findsOneWidget);
  });
}
