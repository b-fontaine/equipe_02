// Tests du parcours complet en 4 pages : choix passeur -> choix traversée -> dé -> résultats -> Finish.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/ouvrir_application.dart';

void main() {
  Future<void> ouvrirOngletTraversees(WidgetTester tester) async {
    await ouvrirApplication(tester);
    await tester.tap(find.text('Traversées'));
    await tester.pumpAndSettle();
  }

  Future<void> verifierLesReglesDAccessibilite(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }

  testWidgets(
    'parcours complet : choix passeur, choix traversée, calcul, résultats et Finish',
    (tester) async {
      await ouvrirOngletTraversees(tester);

      // Page 1 : liste des passeurs avec bouton de sélection.
      expect(find.text('Kaelen des Brumes'), findsOneWidget);
      await tester.tap(find.text('Sélectionner ce personnage').first);
      await tester.pumpAndSettle();

      // Page 2 : liste des traversées adaptées au passeur.
      expect(find.text('Choisir une traversée'), findsOneWidget);
      expect(find.text('Col des Crocs-Cendrés'), findsOneWidget);
      await tester.tap(find.text('Choisir la traversée').first);
      await tester.pumpAndSettle();

      // Page 3 : lancer de dé / calcul (éclat 11 par défaut -> 11 + 5 + 1 = 17, tenu).
      expect(find.text('Lancer de dé'), findsOneWidget);
      await tester.tap(find.text('Calculer avec cet éclat'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('apercu_jet')), findsOneWidget);
      expect(find.text('Résultats'), findsOneWidget);

      await tester.tap(find.text('Résultats'));
      await tester.pumpAndSettle();

      // Page 4 : résultats et récompenses, puis Finish -> retour Page 1.
      expect(find.byKey(const Key('verdict_traversee')), findsOneWidget);
      expect(find.textContaining('Passage tenu'), findsOneWidget);
      expect(find.textContaining('Gain de renom / XP : +100'), findsOneWidget);

      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();

      expect(find.text('Choisir un passeur'), findsOneWidget);
    },
  );

  testWidgets('la page de choix des passeurs respecte l’accessibilité', (
    tester,
  ) async {
    await ouvrirOngletTraversees(tester);
    await verifierLesReglesDAccessibilite(tester);
  });
}
