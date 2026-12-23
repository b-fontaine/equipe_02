// Tests de l'import CSV à l'écran : rapport des lignes rejetées, refus au passeur, accessibilité.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';

import '../../../helpers/gestes_ecran.dart';
import '../../../helpers/ouvrir_application.dart';

void main() {
  const fichier =
      'pseudonyme,voie\n'
      'Corbeau-gris,veneur\n'
      'Brume-07,sorcier\n'
      'Voix-claire,heraut\n';

  testWidgets('le rapport dit les passeurs importés et les lignes rejetées', (
    tester,
  ) async {
    await ouvrirApplication(tester, contenuCsv: fichier);

    await importerLeFichierCsvALEcran(tester);

    expect(find.text('Rapport d’import'), findsOneWidget);
    expect(find.text('2 passeurs importés, 1 ligne rejetée'), findsOneWidget);
    expect(find.text('Ligne 3 : voie inconnue « sorcier »'), findsOneWidget);
  });

  testWidgets('après le rapport, les passeurs importés sont dans le registre', (
    tester,
  ) async {
    await ouvrirApplication(tester, contenuCsv: fichier);
    await importerLeFichierCsvALEcran(tester);

    await fermerLeRapportDImportALEcran(tester);

    expect(find.text('Corbeau-gris'), findsOneWidget);
    expect(find.text('Voix-claire'), findsOneWidget);
    expect(find.text('Veneur · Rang 1 · Souffle 30'), findsOneWidget);
    expect(find.text('Brume-07'), findsNothing);
  });

  testWidgets('annuler le choix du fichier n’affiche aucun rapport', (
    tester,
  ) async {
    await ouvrirApplication(tester);

    await importerLeFichierCsvALEcran(tester);

    expect(find.text('Rapport d’import'), findsNothing);
    expect(find.text('Aucun passeur inscrit.'), findsOneWidget);
  });

  testWidgets('un fichier sans en-tête valide est refusé avec un message', (
    tester,
  ) async {
    await ouvrirApplication(tester, contenuCsv: 'nom,classe\nA,veneur');

    await importerLeFichierCsvALEcran(tester);

    expect(
      find.text(
        'La première ligne du fichier doit nommer les colonnes « pseudonyme » et « voie ».',
      ),
      findsOneWidget,
    );
    expect(find.text('Aucun passeur inscrit.'), findsOneWidget);
  });

  testWidgets('un passeur ne peut pas importer', (tester) async {
    await ouvrirApplication(tester, role: Role.passeur, contenuCsv: fichier);

    await importerLeFichierCsvALEcran(tester);

    expect(
      find.text('Accès refusé : action réservée au rôle Greffier.'),
      findsOneWidget,
    );
    expect(find.text('Aucun passeur inscrit.'), findsOneWidget);
  });

  testWidgets('le rapport d’import respecte les règles d’accessibilité', (
    tester,
  ) async {
    await ouvrirApplication(tester, contenuCsv: fichier);
    await importerLeFichierCsvALEcran(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  });
}
