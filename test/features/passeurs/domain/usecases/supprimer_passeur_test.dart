// Tests du cas d'usage SupprimerPasseur : la fiche disparaît du registre.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/erreur_metier.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/supprimer_passeur.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  const corbeau = Passeur(
    id: 1,
    pseudonyme: 'Corbeau-gris',
    voie: Voie.veneur,
    rang: 1,
    renom: 0,
    souffleActuel: 30,
    proprietaireId: 'pseudo-demo-1',
  );
  final greffier = UtilisateurCourantSimule(role: Role.greffier);

  test('supprime la fiche demandée et laisse les autres', () async {
    final repository = FaussePasseursRepository([
      corbeau,
      corbeau.copyWith(id: 2, pseudonyme: 'Brume-07'),
    ]);

    await SupprimerPasseur(repository, greffier)(1);

    expect(repository.enregistres.map((p) => p.id), [2]);
  });

  test(
    'refuse un passeur, même propriétaire, sans rien supprimer (test de refus)',
    () async {
      final repository = FaussePasseursRepository([corbeau]);
      final proprietaire = UtilisateurCourantSimule(
        identifiant: 'pseudo-demo-1',
        role: Role.passeur,
      );

      await expectLater(
        SupprimerPasseur(repository, proprietaire)(1),
        throwsA(isA<AccesRefuse>()),
      );
      expect(repository.enregistres, [corbeau]);
    },
  );

  test('refuse une fiche inconnue avec le code passeur_introuvable', () async {
    final supprimer = SupprimerPasseur(FaussePasseursRepository(), greffier);

    await expectLater(
      supprimer(99),
      throwsA(
        isA<ErreurMetier>().having(
          (e) => e.code,
          'code',
          'passeur_introuvable',
        ),
      ),
    );
  });
}
