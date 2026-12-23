// Tests de la fiche avec historique et du bandeau « À surveiller » du registre.
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/gestes_ecran.dart';
import '../../../helpers/ouvrir_application.dart';

void main() {
  Future<void> inscrire(WidgetTester tester, String pseudonyme, String voie) =>
      inscrirePasseurALEcran(tester, pseudonyme: pseudonyme, libelleVoie: voie);

  Future<void> ouvrirUneRoute(
    WidgetTester tester, {
    required int usure,
    required int renomPromis,
  }) async {
    await allerAuxRoutesALEcran(tester);
    await ouvrirUneRouteALEcran(
      tester,
      libelleNature: 'Bête',
      peril: 17,
      usure: usure,
      renomPromis: renomPromis,
    );
    await allerAuxTraverseesALEcran(tester);
  }

  Future<void> juger(WidgetTester tester, String pseudonyme, int eclat) =>
      jugerUneTraverseeALEcran(
        tester,
        pseudonyme: pseudonyme,
        numeroRoute: 1,
        eclat: eclat,
      );

  Future<void> allerAuRegistre(WidgetTester tester) async {
    await tester.tap(find.text('Passeurs'));
    await tester.pumpAndSettle();
  }

  group('À surveiller', () {
    testWidgets('un registre sans cas particulier n’a rien à surveiller', (
      tester,
    ) async {
      await ouvrirApplication(tester);

      expect(find.text('Aucun passeur à surveiller.'), findsOneWidget);
    });

    testWidgets('les épuisés et les proches d’un nouveau rang sont annoncés', (
      tester,
    ) async {
      await ouvrirApplication(tester);
      await inscrire(tester, 'Corbeau-gris', 'Lanternier');
      await inscrire(tester, 'Brume-07', 'Veneur');
      await ouvrirUneRoute(tester, usure: 40, renomPromis: 85);
      await juger(tester, 'Corbeau-gris', 5);
      await juger(tester, 'Brume-07', 11);

      await allerAuRegistre(tester);

      expect(find.text('À surveiller'), findsOneWidget);
      expect(find.text('Épuisés : Corbeau-gris'), findsOneWidget);
      expect(
        find.text('Proches d’un nouveau rang : Brume-07 (encore 15)'),
        findsOneWidget,
      );
    });

    testWidgets('un repos retire le passeur des épuisés', (tester) async {
      await ouvrirApplication(tester);
      await inscrire(tester, 'Corbeau-gris', 'Lanternier');
      await ouvrirUneRoute(tester, usure: 40, renomPromis: 20);
      await juger(tester, 'Corbeau-gris', 5);
      await allerAuRegistre(tester);
      expect(find.text('Épuisés : Corbeau-gris'), findsOneWidget);

      await ouvrirLaFicheDe(tester, 'Corbeau-gris');
      await tester.tap(find.text('Accorder un repos'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Retour'));
      await tester.pumpAndSettle();

      expect(find.text('Épuisés : Corbeau-gris'), findsNothing);
    });
  });

  group('historique de la fiche', () {
    testWidgets('une fiche sans traversée l’annonce', (tester) async {
      await ouvrirApplication(tester);
      await inscrire(tester, 'Corbeau-gris', 'Veneur');

      await ouvrirLaFicheDe(tester, 'Corbeau-gris');

      expect(find.text('Historique des traversées'), findsOneWidget);
      expect(find.text('Aucune traversée pour ce passeur.'), findsOneWidget);
    });

    testWidgets(
      'la fiche liste les traversées du passeur, les plus récentes d’abord',
      (tester) async {
        await ouvrirApplication(tester);
        await inscrire(tester, 'Corbeau-gris', 'Veneur');
        await inscrire(tester, 'Brume-07', 'Pisteur');
        await ouvrirUneRoute(tester, usure: 3, renomPromis: 20);
        await juger(tester, 'Corbeau-gris', 11);
        await juger(tester, 'Brume-07', 14);
        await juger(tester, 'Corbeau-gris', 12);

        await allerAuRegistre(tester);
        await ouvrirLaFicheDe(tester, 'Corbeau-gris');

        final recente = find.text(
          'Éclat 12 · Total 18 · Souffle perdu 0 · Renom gagné 20',
        );
        final ancienne = find.text(
          'Éclat 11 · Total 17 · Souffle perdu 0 · Renom gagné 20',
        );
        expect(recente, findsOneWidget);
        expect(ancienne, findsOneWidget);
        expect(
          tester.getTopLeft(recente).dy,
          lessThan(tester.getTopLeft(ancienne).dy),
        );
        expect(find.textContaining('Éclat 14'), findsNothing);
      },
    );

    testWidgets('un changement de rang apparaît dans l’historique', (
      tester,
    ) async {
      await ouvrirApplication(tester);
      await inscrire(tester, 'Corbeau-gris', 'Veneur');
      await ouvrirUneRoute(tester, usure: 3, renomPromis: 120);
      await juger(tester, 'Corbeau-gris', 11);

      await allerAuRegistre(tester);
      await ouvrirLaFicheDe(tester, 'Corbeau-gris');

      expect(
        find.text(
          'Éclat 11 · Total 17 · Souffle perdu 0 · Renom gagné 120 · Rang 1 → 2',
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'la fiche avec historique respecte les règles d’accessibilité',
      (tester) async {
        await ouvrirApplication(tester);
        await inscrire(tester, 'Corbeau-gris', 'Veneur');
        await ouvrirUneRoute(tester, usure: 3, renomPromis: 20);
        await juger(tester, 'Corbeau-gris', 11);
        await allerAuRegistre(tester);
        await ouvrirLaFicheDe(tester, 'Corbeau-gris');

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      },
    );
  });
}
