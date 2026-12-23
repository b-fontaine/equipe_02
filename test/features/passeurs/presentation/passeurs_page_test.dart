// Tests de l'écran du registre : inscription, mention d'information et règles d'accessibilité.
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/gestes_ecran.dart';
import '../../../helpers/ouvrir_application.dart';

void main() {
  testWidgets('le registre vide l’annonce', (tester) async {
    await ouvrirApplication(tester);

    expect(find.text('Aucun passeur inscrit.'), findsOneWidget);
  });

  testWidgets('affiche la mention d’information sur les données', (
    tester,
  ) async {
    await ouvrirApplication(tester);

    expect(find.textContaining('pseudonymes fictifs'), findsOneWidget);
  });

  testWidgets('un passeur inscrit apparaît avec son souffle du rang 1', (
    tester,
  ) async {
    await ouvrirApplication(tester);

    await inscrirePasseurALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      libelleVoie: 'Veneur',
    );

    expect(find.text('Corbeau-gris'), findsOneWidget);
    expect(find.text('Veneur · Rang 1 · Souffle 30'), findsOneWidget);
    expect(find.text('Aucun passeur inscrit.'), findsNothing);
  });

  testWidgets('un pseudonyme vide est refusé avec un message', (tester) async {
    await ouvrirApplication(tester);

    await inscrirePasseurALEcran(
      tester,
      pseudonyme: '',
      libelleVoie: 'Pisteur',
    );

    expect(find.textContaining('pseudonyme doit comporter'), findsOneWidget);
    expect(find.text('Aucun passeur inscrit.'), findsOneWidget);
  });

  Future<void> verifierLesReglesDAccessibilite(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }

  testWidgets('le registre respecte les règles d’accessibilité', (
    tester,
  ) async {
    await ouvrirApplication(tester);
    await verifierLesReglesDAccessibilite(tester);

    await inscrirePasseurALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      libelleVoie: 'Héraut',
    );
    await verifierLesReglesDAccessibilite(tester);
  });
}
