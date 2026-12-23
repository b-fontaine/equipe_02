// Gestes d'écran partagés par les tests d'écran et les étapes des scénarios du registre.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ouvre le formulaire d'inscription, le remplit et le valide.
Future<void> inscrirePasseurALEcran(
  WidgetTester tester, {
  required String pseudonyme,
  required String libelleVoie,
}) async {
  await tester.tap(find.text('Inscrire un passeur'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('champ_pseudonyme')), pseudonyme);
  await tester.tap(find.byKey(const Key('champ_voie')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(libelleVoie).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Inscrire'));
  await tester.pumpAndSettle();
}
