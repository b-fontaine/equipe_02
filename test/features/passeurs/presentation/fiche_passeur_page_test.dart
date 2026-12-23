// Tests de l'écran de la fiche d'un passeur : consultation, modification, suppression.
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/gestes_ecran.dart';
import '../../../helpers/ouvrir_application.dart';

void main() {
  Future<void> ouvrirUneFiche(WidgetTester tester) async {
    await ouvrirApplication(tester);
    await inscrirePasseurALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      libelleVoie: 'Veneur',
    );
    await ouvrirLaFicheDe(tester, 'Corbeau-gris');
  }

  testWidgets('la fiche montre la voie, le rang, le renom et le souffle', (
    tester,
  ) async {
    await ouvrirUneFiche(tester);

    expect(find.text('Voie : Veneur'), findsOneWidget);
    expect(find.text('Rang : 1 · Marcheur'), findsOneWidget);
    expect(find.text('Renom : 0'), findsOneWidget);
    expect(find.text('Souffle : 30'), findsOneWidget);
  });

  testWidgets('renommer le passeur met à jour la fiche et le registre', (
    tester,
  ) async {
    await ouvrirUneFiche(tester);

    await renommerLePasseurALEcran(tester, 'Corbeau-blanc');

    expect(find.text('Corbeau-blanc'), findsOneWidget);
    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();
    expect(find.text('Corbeau-blanc'), findsOneWidget);
    expect(find.text('Corbeau-gris'), findsNothing);
  });

  testWidgets('un pseudonyme vide est refusé avec un message', (tester) async {
    await ouvrirUneFiche(tester);

    await renommerLePasseurALEcran(tester, '');

    expect(find.textContaining('pseudonyme doit comporter'), findsOneWidget);
    expect(find.text('Corbeau-gris'), findsOneWidget);
  });

  testWidgets('supprimer la fiche la retire du registre', (tester) async {
    await ouvrirUneFiche(tester);

    await supprimerLaFicheALEcran(tester);

    expect(find.text('Aucun passeur inscrit.'), findsOneWidget);
    expect(find.text('Corbeau-gris'), findsNothing);
  });

  testWidgets('annuler la suppression garde la fiche', (tester) async {
    await ouvrirUneFiche(tester);

    await tester.tap(find.text('Supprimer la fiche'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(find.text('Voie : Veneur'), findsOneWidget);
  });

  testWidgets('la fiche respecte les règles d’accessibilité', (tester) async {
    await ouvrirUneFiche(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  });
}
