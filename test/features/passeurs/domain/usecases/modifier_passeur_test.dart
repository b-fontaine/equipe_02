// Tests du cas d'usage ModifierPasseur : seul le pseudonyme change, jamais le reste de la fiche.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/erreur_metier.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/modifier_passeur.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  const corbeau = Passeur(
    id: 1,
    pseudonyme: 'Corbeau-gris',
    voie: Voie.veneur,
    rang: 2,
    renom: 120,
    souffleActuel: 25,
    proprietaireId: 'pseudo-demo-1',
  );
  const brume = Passeur(
    id: 2,
    pseudonyme: 'Brume-07',
    voie: Voie.pisteur,
    rang: 1,
    renom: 0,
    souffleActuel: 22,
  );
  late FaussePasseursRepository repository;
  late ModifierPasseur modifier;

  setUp(() {
    repository = FaussePasseursRepository([corbeau, brume]);
    modifier = ModifierPasseur(
      repository,
      UtilisateurCourantSimule(role: Role.greffier),
    );
  });

  group('droits', () {
    ModifierPasseur commePasseur(String identifiant) => ModifierPasseur(
      repository,
      UtilisateurCourantSimule(identifiant: identifiant, role: Role.passeur),
    );

    test('un passeur modifie la fiche dont il est propriétaire', () async {
      final modifie = await commePasseur('pseudo-demo-1')(
        id: 1,
        pseudonyme: 'Corbeau-blanc',
      );

      expect(modifie.pseudonyme, 'Corbeau-blanc');
    });

    test(
      'un passeur ne modifie pas la fiche d’un autre (test de refus)',
      () async {
        await expectLater(
          commePasseur('pseudo-demo-2')(id: 1, pseudonyme: 'Corbeau-blanc'),
          throwsA(isA<AccesRefuse>()),
        );
        expect(await repository.lire(1), corbeau);
      },
    );

    test(
      'un passeur ne modifie pas une fiche sans propriétaire (test de refus)',
      () async {
        await expectLater(
          commePasseur('pseudo-demo-1')(id: 2, pseudonyme: 'Autre'),
          throwsA(isA<AccesRefuse>()),
        );
        expect(await repository.lire(2), brume);
      },
    );
  });

  Matcher refusAvecCode(String code) =>
      throwsA(isA<ErreurMetier>().having((e) => e.code, 'code', code));

  test('change le pseudonyme et garde tout le reste de la fiche', () async {
    final modifie = await modifier(id: 1, pseudonyme: '  Corbeau-blanc ');

    expect(modifie, corbeau.copyWith(pseudonyme: 'Corbeau-blanc'));
    expect(await repository.lire(1), modifie);
  });

  test('accepte de garder son propre pseudonyme', () async {
    final modifie = await modifier(id: 1, pseudonyme: 'Corbeau-gris');

    expect(modifie, corbeau);
  });

  for (final invalide in ['', '  ', 'x' * 41]) {
    test('refuse un pseudonyme de ${invalide.length} caractères', () async {
      await expectLater(
        modifier(id: 1, pseudonyme: invalide),
        refusAvecCode('pseudonyme_invalide'),
      );
      expect(await repository.lire(1), corbeau);
    });
  }

  test('refuse le pseudonyme d’un autre passeur', () async {
    await expectLater(
      modifier(id: 1, pseudonyme: 'Brume-07'),
      refusAvecCode('pseudonyme_deja_pris'),
    );
    expect(await repository.lire(1), corbeau);
  });

  test('refuse une fiche inconnue', () async {
    await expectLater(
      modifier(id: 99, pseudonyme: 'Nouveau'),
      refusAvecCode('passeur_introuvable'),
    );
  });
}
