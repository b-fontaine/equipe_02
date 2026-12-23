// Gestes d'écran partagés par les tests d'écran et les étapes des scénarios du registre.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ouvre le formulaire d'inscription, le remplit et le valide.
Future<void> inscrirePasseurALEcran(
  WidgetTester tester, {
  required String pseudonyme,
  required String libelleVoie,
  String? proprietaire,
}) async {
  await tester.tap(find.text('Inscrire un passeur'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('champ_pseudonyme')), pseudonyme);
  if (proprietaire != null) {
    await tester.enterText(
      find.byKey(const Key('champ_proprietaire')),
      proprietaire,
    );
  }
  await tester.tap(find.byKey(const Key('champ_voie')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(libelleVoie).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Inscrire'));
  await tester.pumpAndSettle();
}

/// Depuis le registre : lance l'import et attend le rapport.
Future<void> importerLeFichierCsvALEcran(WidgetTester tester) async {
  await tester.tap(find.text('Importer des passeurs (CSV)'));
  await tester.pumpAndSettle();
}

/// Ferme le rapport d'import.
Future<void> fermerLeRapportDImportALEcran(WidgetTester tester) async {
  await tester.tap(find.text('Fermer'));
  await tester.pumpAndSettle();
}

/// Depuis le registre vide : charge le jeu de démonstration.
Future<void> chargerLeJeuDeDemonstrationALEcran(WidgetTester tester) async {
  await tester.tap(find.text('Charger le jeu de démonstration'));
  await tester.pumpAndSettle();
}

/// Ouvre l'onglet « Routes » de la barre de navigation.
Future<void> allerAuxRoutesALEcran(WidgetTester tester) async {
  await tester.tap(find.text('Routes'));
  await tester.pumpAndSettle();
}

/// Ouvre l'onglet « Traversées » de la barre de navigation.
Future<void> allerAuxTraverseesALEcran(WidgetTester tester) async {
  await tester.tap(find.text('Traversées'));
  await tester.pumpAndSettle();
}

/// Ouvre le formulaire d'une route, le remplit et le valide.
Future<void> ouvrirUneRouteALEcran(
  WidgetTester tester, {
  required String libelleNature,
  required int peril,
  required int usure,
  required int renomPromis,
}) async {
  await tester.tap(find.text('Ouvrir une route'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('champ_nature')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(libelleNature).last);
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('champ_peril')), '$peril');
  await tester.enterText(find.byKey(const Key('champ_usure')), '$usure');
  await tester.enterText(
    find.byKey(const Key('champ_renom_promis')),
    '$renomPromis',
  );
  await tester.tap(find.text('Ouvrir'));
  await tester.pumpAndSettle();
}

/// Depuis l'onglet « Traversées » : choisit le passeur et la route, saisit l'éclat, puis juge.
Future<void> jugerUneTraverseeALEcran(
  WidgetTester tester, {
  required String pseudonyme,
  required int numeroRoute,
  required int eclat,
}) async {
  await tester.tap(find.byKey(const Key('champ_passeur')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(pseudonyme).last);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('champ_route')));
  await tester.pumpAndSettle();
  await tester.tap(find.textContaining('Route n° $numeroRoute ·').last);
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('champ_eclat')), '$eclat');
  await tester.tap(find.text('Juger la traversée'));
  await tester.pumpAndSettle();
}

/// Choisit un rôle dans le sélecteur de la barre de titre.
Future<void> choisirLeRoleALEcran(
  WidgetTester tester,
  String libelleRole,
) async {
  await tester.tap(find.text(libelleRole));
  await tester.pumpAndSettle();
}

/// Ouvre la fiche du passeur dont le pseudonyme est affiché dans le registre.
Future<void> ouvrirLaFicheDe(WidgetTester tester, String pseudonyme) async {
  await tester.tap(find.text(pseudonyme));
  await tester.pumpAndSettle();
}

/// Depuis la fiche : ouvre le formulaire de modification du pseudonyme et le valide.
Future<void> renommerLePasseurALEcran(
  WidgetTester tester,
  String nouveauPseudonyme,
) async {
  await tester.tap(find.text('Modifier le pseudonyme'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('champ_nouveau_pseudonyme')),
    nouveauPseudonyme,
  );
  await tester.tap(find.text('Enregistrer'));
  await tester.pumpAndSettle();
}

/// Depuis la fiche : demande la suppression et la confirme.
Future<void> supprimerLaFicheALEcran(WidgetTester tester) async {
  await tester.tap(find.text('Supprimer la fiche'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Supprimer'));
  await tester.pumpAndSettle();
}
