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
      usure: 3,
      renomPromis: 20,
    );
    await allerAuxTraverseesALEcran(tester);
  }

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
