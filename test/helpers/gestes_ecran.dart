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
