// Tests des droits à l'écran : le rôle choisi décide de ce que l'utilisateur peut faire.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';

import '../../../helpers/gestes_ecran.dart';
import '../../../helpers/ouvrir_application.dart';

void main() {
  const refusGreffier = 'Accès refusé : action réservée au rôle Greffier.';
  const refusGreffierOuProprietaire =
      'Accès refusé : action réservée au rôle Greffier ou au propriétaire de la fiche.';

  testWidgets('le sélecteur propose les rôles greffier et passeur', (
    tester,
  ) async {
    await ouvrirApplication(tester);

    expect(find.text('Greffier'), findsOneWidget);
    expect(find.text('Passeur'), findsOneWidget);
  });

  testWidgets('un passeur ne peut pas inscrire un passeur', (tester) async {
    await ouvrirApplication(tester, role: Role.passeur);

    await inscrirePasseurALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      libelleVoie: 'Veneur',
    );

    expect(find.text(refusGreffier), findsOneWidget);
    expect(find.text('Aucun passeur inscrit.'), findsOneWidget);
  });

  testWidgets('un passeur modifie la fiche dont il est propriétaire', (
    tester,
  ) async {
    await ouvrirApplication(tester);
    await inscrirePasseurALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      libelleVoie: 'Veneur',
      proprietaire: 'pseudo-demo-1',
    );
    await choisirLeRoleALEcran(tester, 'Passeur');

    await ouvrirLaFicheDe(tester, 'Corbeau-gris');
    await renommerLePasseurALEcran(tester, 'Corbeau-blanc');

    expect(find.text('Corbeau-blanc'), findsOneWidget);
  });

  testWidgets('un passeur ne modifie pas la fiche d’un autre', (tester) async {
    await ouvrirApplication(tester);
    await inscrirePasseurALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      libelleVoie: 'Veneur',
      proprietaire: 'pseudo-demo-2',
    );
    await choisirLeRoleALEcran(tester, 'Passeur');

    await ouvrirLaFicheDe(tester, 'Corbeau-gris');
    await renommerLePasseurALEcran(tester, 'Corbeau-blanc');

    expect(find.text(refusGreffierOuProprietaire), findsOneWidget);
    expect(find.text('Corbeau-gris'), findsOneWidget);
  });

  testWidgets('un passeur ne supprime pas une fiche, même la sienne', (
    tester,
  ) async {
    await ouvrirApplication(tester);
    await inscrirePasseurALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      libelleVoie: 'Veneur',
      proprietaire: 'pseudo-demo-1',
    );
    await choisirLeRoleALEcran(tester, 'Passeur');

    await ouvrirLaFicheDe(tester, 'Corbeau-gris');
    await supprimerLaFicheALEcran(tester);

    expect(find.text(refusGreffier), findsOneWidget);
    expect(find.text('Voie : Veneur'), findsOneWidget);
  });
}
