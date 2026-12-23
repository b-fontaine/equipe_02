// Tests de l'écran des traversées : jugement d'une traversée, refus au passeur, accessibilité.
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/gestes_ecran.dart';
import '../../../helpers/ouvrir_application.dart';

void main() {
  /// Un passeur, une route, puis l'onglet des traversées.
  Future<void> preparer(
    WidgetTester tester, {
    required String libelleVoie,
    required String libelleNature,
    required int peril,
    int usure = 3,
  }) async {
    await ouvrirApplication(tester);
    await inscrirePasseurALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      libelleVoie: libelleVoie,
    );
    await allerAuxRoutesALEcran(tester);
    await ouvrirUneRouteALEcran(
      tester,
      libelleNature: libelleNature,
      peril: peril,
      usure: usure,
      renomPromis: 20,
    );
    await allerAuxTraverseesALEcran(tester);
  }

  /// Épuise un lanternier (souffle 16) : une route d'usure 40 qu'il rompt.
  Future<void> epuiser(WidgetTester tester) async {
    await preparer(
      tester,
      libelleVoie: 'Lanternier',
      libelleNature: 'Bête',
      peril: 17,
      usure: 40,
    );
    await jugerUneTraverseeALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      numeroRoute: 1,
      eclat: 5,
    );
  }

  testWidgets('le dernier jugement dit le souffle perdu et le renom gagné', (
    tester,
  ) async {
    await preparer(
      tester,
      libelleVoie: 'Veneur',
      libelleNature: 'Bête',
      peril: 30,
    );

    await jugerUneTraverseeALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      numeroRoute: 1,
      eclat: 10,
    );

    expect(find.text('Souffle perdu : 3 · Renom gagné : 5'), findsOneWidget);
  });

  testWidgets('un passage tenu cumule le renom et change le rang', (
    tester,
  ) async {
    await ouvrirApplication(tester);
    await inscrirePasseurALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      libelleVoie: 'Veneur',
    );
    await allerAuxRoutesALEcran(tester);
    await ouvrirUneRouteALEcran(
      tester,
      libelleNature: 'Bête',
      peril: 17,
      usure: 3,
      renomPromis: 120,
    );
    await allerAuxTraverseesALEcran(tester);

    await jugerUneTraverseeALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      numeroRoute: 1,
      eclat: 11,
    );

    expect(find.text('Souffle perdu : 0 · Renom gagné : 120'), findsOneWidget);
    expect(find.text('Nouveau rang : 2 · Guetteur'), findsOneWidget);
    await tester.tap(find.text('Passeurs'));
    await tester.pumpAndSettle();
    expect(find.text('Veneur · Rang 2 · Souffle 40'), findsOneWidget);
    await ouvrirLaFicheDe(tester, 'Corbeau-gris');
    expect(find.text('Renom : 120'), findsOneWidget);
    expect(find.text('Rang : 2 · Guetteur'), findsOneWidget);
  });

  testWidgets('un passage rompu use le souffle, visible dans le registre', (
    tester,
  ) async {
    await preparer(
      tester,
      libelleVoie: 'Veneur',
      libelleNature: 'Bête',
      peril: 30,
    );

    await jugerUneTraverseeALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      numeroRoute: 1,
      eclat: 10,
    );
    await tester.tap(find.text('Passeurs'));
    await tester.pumpAndSettle();

    expect(find.text('Veneur · Rang 1 · Souffle 27'), findsOneWidget);
  });

  testWidgets('un passeur épuisé est annoncé et ne peut plus être jugé', (
    tester,
  ) async {
    await epuiser(tester);

    await jugerUneTraverseeALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      numeroRoute: 1,
      eclat: 15,
    );

    expect(
      find.text('Le passeur est épuisé (0 souffle) et doit se reposer.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Passeurs'));
    await tester.pumpAndSettle();
    expect(
      find.text('Lanternier · Rang 1 · Souffle 0 · Épuisé'),
      findsOneWidget,
    );
  });

  testWidgets('un repos rend au passeur épuisé le souffle de son rang', (
    tester,
  ) async {
    await epuiser(tester);
    await tester.tap(find.text('Passeurs'));
    await tester.pumpAndSettle();
    await ouvrirLaFicheDe(tester, 'Corbeau-gris');
    expect(find.text('Épuisé'), findsOneWidget);

    await tester.tap(find.text('Accorder un repos'));
    await tester.pumpAndSettle();

    expect(find.text('Souffle : 16'), findsOneWidget);
    expect(find.text('Épuisé'), findsNothing);
    expect(find.text('Accorder un repos'), findsNothing);
  });

  testWidgets('un passeur ne peut pas accorder de repos', (tester) async {
    await epuiser(tester);
    await choisirLeRoleALEcran(tester, 'Passeur');
    await tester.tap(find.text('Passeurs'));
    await tester.pumpAndSettle();
    await ouvrirLaFicheDe(tester, 'Corbeau-gris');

    await tester.tap(find.text('Accorder un repos'));
    await tester.pumpAndSettle();

    expect(
      find.text('Accès refusé : action réservée au rôle Greffier.'),
      findsOneWidget,
    );
    expect(find.text('Souffle : 0'), findsOneWidget);
  });

  testWidgets('aucune traversée n’est jugée au départ', (tester) async {
    await ouvrirApplication(tester);

    await allerAuxTraverseesALEcran(tester);

    expect(find.text('Aucune traversée jugée.'), findsOneWidget);
  });

  testWidgets(
    'un veneur de rang 1 tient une route de bête avec un éclat de 11',
    (tester) async {
      await preparer(
        tester,
        libelleVoie: 'Veneur',
        libelleNature: 'Bête',
        peril: 17,
      );

      await jugerUneTraverseeALEcran(
        tester,
        pseudonyme: 'Corbeau-gris',
        numeroRoute: 1,
        eclat: 11,
      );

      expect(find.text('Total : 17 · Passage tenu'), findsOneWidget);
      expect(find.text('Éclat 11 · Total 17 · Passage tenu'), findsOneWidget);
    },
  );

  testWidgets('avec un éclat de 10, le même veneur rompt le passage', (
    tester,
  ) async {
    await preparer(
      tester,
      libelleVoie: 'Veneur',
      libelleNature: 'Bête',
      peril: 17,
    );

    await jugerUneTraverseeALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      numeroRoute: 1,
      eclat: 10,
    );

    expect(find.text('Total : 16 · Passage rompu'), findsOneWidget);
  });

  testWidgets('un héraut de rang 1 tient une route de faction de péril 10', (
    tester,
  ) async {
    await preparer(
      tester,
      libelleVoie: 'Héraut',
      libelleNature: 'Faction',
      peril: 10,
    );

    await jugerUneTraverseeALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      numeroRoute: 1,
      eclat: 10,
    );

    expect(find.text('Total : 16 · Passage tenu'), findsOneWidget);
  });

  testWidgets('un éclat de 20 est une pleine cendrelune : passage tenu', (
    tester,
  ) async {
    await preparer(
      tester,
      libelleVoie: 'Veneur',
      libelleNature: 'Bête',
      peril: 50,
    );

    await jugerUneTraverseeALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      numeroRoute: 1,
      eclat: 20,
    );

    expect(
      find.text('Total : 26 · Passage tenu (pleine cendrelune)'),
      findsOneWidget,
    );
  });

  testWidgets('un éclat de 1 est une lune noire : passage rompu', (
    tester,
  ) async {
    await preparer(
      tester,
      libelleVoie: 'Veneur',
      libelleNature: 'Bête',
      peril: 3,
    );

    await jugerUneTraverseeALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      numeroRoute: 1,
      eclat: 1,
    );

    expect(find.text('Total : 7 · Passage rompu (lune noire)'), findsOneWidget);
  });

  testWidgets('un éclat de 21 est refusé avec un message', (tester) async {
    await preparer(
      tester,
      libelleVoie: 'Veneur',
      libelleNature: 'Bête',
      peril: 17,
    );

    await jugerUneTraverseeALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      numeroRoute: 1,
      eclat: 21,
    );

    expect(
      find.text('L’éclat de la lune doit être un entier de 1 à 20.'),
      findsOneWidget,
    );
    expect(find.text('Aucune traversée jugée.'), findsOneWidget);
  });

  testWidgets('sans choix de passeur ni de route, un message le demande', (
    tester,
  ) async {
    await ouvrirApplication(tester);
    await allerAuxTraverseesALEcran(tester);

    await tester.tap(find.text('Juger la traversée'));
    await tester.pumpAndSettle();

    expect(find.text('Choisissez un passeur et une route.'), findsOneWidget);
  });

  testWidgets('un passeur ne peut pas juger une traversée', (tester) async {
    await preparer(
      tester,
      libelleVoie: 'Veneur',
      libelleNature: 'Bête',
      peril: 17,
    );
    await choisirLeRoleALEcran(tester, 'Passeur');

    await jugerUneTraverseeALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      numeroRoute: 1,
      eclat: 11,
    );

    expect(
      find.text('Accès refusé : action réservée au rôle Greffier.'),
      findsOneWidget,
    );
    expect(find.text('Aucune traversée jugée.'), findsOneWidget);
  });

  testWidgets('l’écran des traversées respecte les règles d’accessibilité', (
    tester,
  ) async {
    await preparer(
      tester,
      libelleVoie: 'Veneur',
      libelleNature: 'Bête',
      peril: 17,
    );
    await jugerUneTraverseeALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      numeroRoute: 1,
      eclat: 11,
    );

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  });
}
