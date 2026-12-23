// Tests du cas d'usage InscrirePasseur : un passeur naît au rang 1 avec le souffle de sa voie.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/erreur_metier.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/inscrire_passeur.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  late FaussePasseursRepository repository;
  late InscrirePasseur inscrire;

  setUp(() {
    repository = FaussePasseursRepository();
    inscrire = InscrirePasseur(
      repository,
      UtilisateurCourantSimule(role: Role.greffier),
    );
  });

  test('refuse un passeur et n’enregistre rien (test de refus)', () async {
    final parUnPasseur = InscrirePasseur(
      repository,
      UtilisateurCourantSimule(role: Role.passeur),
    );

    await expectLater(
      parUnPasseur(pseudonyme: 'Corbeau-gris', voie: Voie.veneur),
      throwsA(isA<AccesRefuse>()),
    );
    expect(repository.enregistres, isEmpty);
  });

  for (final voie in Voie.values) {
    test(
      'inscrit un ${voie.name} au rang 1 avec le souffle de sa voie',
      () async {
        final passeur = await inscrire(pseudonyme: 'Corbeau-gris', voie: voie);

        expect(passeur.id, isNotNull);
        expect(passeur.voie, voie);
        expect(passeur.rang, 1);
        expect(passeur.renom, 0);
        expect(passeur.souffleActuel, voie.souffleRang1);
        expect(repository.enregistres, [passeur]);
      },
    );
  }

  test('garde le propriétaire de la fiche quand il est donné', () async {
    final passeur = await inscrire(
      pseudonyme: 'Lanterne-pâle',
      voie: Voie.lanternier,
      proprietaireId: 'pseudo-demo-1',
    );

    expect(passeur.proprietaireId, 'pseudo-demo-1');
  });

  test('retire les espaces autour du pseudonyme', () async {
    final passeur = await inscrire(
      pseudonyme: '  Brume-claire ',
      voie: Voie.pisteur,
    );

    expect(passeur.pseudonyme, 'Brume-claire');
  });

  for (final invalide in ['', '   ', 'x' * 41]) {
    test(
      'refuse un pseudonyme de ${invalide.length} caractères sans rien enregistrer',
      () async {
        await expectLater(
          inscrire(pseudonyme: invalide, voie: Voie.veneur),
          throwsA(
            isA<ErreurMetier>().having(
              (e) => e.code,
              'code',
              'pseudonyme_invalide',
            ),
          ),
        );
        expect(repository.enregistres, isEmpty);
      },
    );
  }

  test('refuse un pseudonyme déjà pris', () async {
    await inscrire(pseudonyme: 'Corbeau-gris', voie: Voie.veneur);

    await expectLater(
      inscrire(pseudonyme: 'Corbeau-gris', voie: Voie.heraut),
      throwsA(
        isA<ErreurMetier>().having(
          (e) => e.code,
          'code',
          'pseudonyme_deja_pris',
        ),
      ),
    );
    expect(repository.enregistres, hasLength(1));
  });
}
