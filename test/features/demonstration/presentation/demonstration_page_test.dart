// Tests du bouton « Charger le jeu de démonstration » du registre.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';

import '../../../helpers/gestes_ecran.dart';
import '../../../helpers/ouvrir_application.dart';

void main() {
  const resume =
      'Jeu de démonstration chargé : 60 passeurs, 30 routes, 600 traversées.';

  testWidgets(
    'le greffier charge le jeu : le registre, les routes et les traversées se remplissent',
    (tester) async {
      await ouvrirApplication(tester);

      await chargerLeJeuDeDemonstrationALEcran(tester);

      expect(find.text(resume), findsOneWidget);
      expect(find.text('Aucun passeur inscrit.'), findsNothing);
      expect(find.text('Aucune route ouverte.'), findsNothing);
      await allerAuxTraverseesALEcran(tester);
      expect(find.text('Aucune traversée jugée.'), findsNothing);
    },
  );

  testWidgets('le bouton n’apparaît plus quand le registre est rempli', (
    tester,
  ) async {
    await ouvrirApplication(tester);
    await chargerLeJeuDeDemonstrationALEcran(tester);

    expect(find.text('Charger le jeu de démonstration'), findsNothing);
  });

  testWidgets('un passeur ne peut pas charger le jeu, et rien n’est créé', (
    tester,
  ) async {
    await ouvrirApplication(tester, role: Role.passeur);

    await chargerLeJeuDeDemonstrationALEcran(tester);

    expect(
      find.text('Accès refusé : action réservée au rôle Greffier.'),
      findsOneWidget,
    );
    expect(find.text('Aucun passeur inscrit.'), findsOneWidget);
  });

  testWidgets(
    'le registre de démonstration respecte les règles d’accessibilité',
    (tester) async {
      await ouvrirApplication(tester);
      await chargerLeJeuDeDemonstrationALEcran(tester);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    },
  );
}
