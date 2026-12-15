// Tests widget de la fiche d'Hécate (FichePasseurPage) : stats, routes, trace, épuisement/repos et accessibilité.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/ouvrir_application.dart';

void main() {
  Future<void> scrollEtCliquer(WidgetTester tester, Finder cible) async {
    await tester.scrollUntilVisible(
      cible,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(cible);
    await tester.pumpAndSettle();
  }

  Future<void> ouvrirFicheHecate(WidgetTester tester) async {
    await ouvrirApplication(tester);
    await tester.tap(find.text('Traversées'));
    await tester.pumpAndSettle();

    await scrollEtCliquer(tester, find.byKey(const Key('fiche_Hécate')));
  }

  testWidgets(
    'affiche la fiche d’Hécate, juge une traversée, met à jour son rang et garde la trace',
    (tester) async {
      await ouvrirFicheHecate(tester);

      expect(find.text('Fiche de Hécate'), findsOneWidget);
      expect(find.textContaining('Lanternier · Mirages (+5)'), findsOneWidget);
      expect(find.text('Souffle : 16 / 16'), findsOneWidget);
      expect(find.text('Renom : 0 / 100 (prochain rang)'), findsOneWidget);
      expect(find.text('Trace des trajets (0)'), findsOneWidget);

      // Tente la route Marais aux Faux-Feux (Mirage, péril 16, renom 110).
      // Éclat 11 par défaut : 11 + 5 + 1 = 17 >= 16 -> Passage tenu, +110 renom -> Rang 2.
      final routeCard = find.ancestor(
        of: find.text('Marais aux Faux-Feux'),
        matching: find.byType(Card),
      );
      final tenterBtn = find.descendant(
        of: routeCard,
        matching: find.text('Tenter la traversée'),
      );
      await scrollEtCliquer(tester, tenterBtn);

      await tester.tap(find.text('Calculer avec cet éclat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Résultats'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();

      // Réouvre la fiche d'Hécate pour vérifier la mise à jour et la trace.
      await scrollEtCliquer(tester, find.byKey(const Key('fiche_Hécate')));

      expect(find.textContaining('Rang 2 / 5'), findsOneWidget);
      expect(find.text('Souffle : 22 / 22'), findsOneWidget);
      expect(find.text('Renom : 110 / 300 (prochain rang)'), findsOneWidget);
      expect(find.text('Trace des trajets (1)'), findsOneWidget);
      expect(
        find.textContaining('Passage tenu · Marais aux Faux-Feux'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'bloque Hécate à 0 de souffle puis restaure avec Accorder un repos',
    (tester) async {
      await ouvrirFicheHecate(tester);

      Future<void> tenterEchecCritique() async {
        final routeCard = find.ancestor(
          of: find.text('Marais aux Faux-Feux'),
          matching: find.byType(Card),
        );
        final tenterBtn = find.descendant(
          of: routeCard,
          matching: find.text('Tenter la traversée'),
        );
        await scrollEtCliquer(tester, tenterBtn);

        await tester.enterText(find.byKey(const Key('champ_eclat')), '1');
        await tester.tap(find.text('Calculer avec cet éclat'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Résultats'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Finish'));
        await tester.pumpAndSettle();

        await scrollEtCliquer(tester, find.byKey(const Key('fiche_Hécate')));
      }

      // 1er échec lune noire : 16 - 14 = 2 souffle.
      await tenterEchecCritique();
      expect(find.text('Souffle : 2 / 16'), findsOneWidget);

      // 2e échec lune noire : 2 - 2 = 0 souffle -> épuisée.
      await tenterEchecCritique();
      expect(find.text('Souffle : 0 / 16'), findsOneWidget);
      expect(find.text('Épuisé'), findsOneWidget);
      expect(
        find.textContaining('est épuisé et ne peut plus partir sans un repos'),
        findsOneWidget,
      );

      final boutonTenter = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Tenter la traversée').first,
      );
      expect(boutonTenter.onPressed, isNull);

      // Accorder un repos restaure le souffle à 16 / 16.
      await scrollEtCliquer(tester, find.text('Accorder un repos'));

      expect(find.text('Souffle : 16 / 16'), findsOneWidget);
      expect(find.text('Épuisé'), findsNothing);
    },
  );

  testWidgets('la fiche d’Hécate respecte l’accessibilité', (tester) async {
    await ouvrirFicheHecate(tester);
    expect(find.text('Fiche de Hécate'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  });
}
