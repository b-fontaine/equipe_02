// Tests du cas d'usage AccorderRepos : un passeur épuisé retrouve tout le souffle de son rang.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/erreur_metier.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/accorder_repos.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  const epuise = Passeur(
    id: 1,
    pseudonyme: 'Corbeau-gris',
    voie: Voie.veneur,
    rang: 3,
    renom: 320,
    souffleActuel: 0,
    proprietaireId: 'pseudo-demo-1',
  );
  const vaillant = Passeur(
    id: 2,
    pseudonyme: 'Brume-07',
    voie: Voie.pisteur,
    rang: 1,
    renom: 0,
    souffleActuel: 5,
  );
  late FaussePasseursRepository repository;

  setUp(() => repository = FaussePasseursRepository([epuise, vaillant]));

  AccorderRepos construire(Role role) =>
      AccorderRepos(repository, UtilisateurCourantSimule(role: role));

  Matcher refusAvecCode(String code) =>
      throwsA(isA<ErreurMetier>().having((e) => e.code, 'code', code));

  test('remet le passeur épuisé au souffle maximum de son rang', () async {
    final repose = await construire(Role.greffier)(1);

    expect(repose.souffleActuel, Voie.veneur.souffleMaximum(3));
    expect(repose, epuise.copyWith(souffleActuel: 50));
    expect(await repository.lire(1), repose);
  });

  test('refuse un passeur qui n’est pas épuisé', () async {
    await expectLater(
      construire(Role.greffier)(2),
      refusAvecCode('passeur_non_epuise'),
    );
    expect((await repository.lire(2))?.souffleActuel, 5);
  });

  test('refuse une fiche inconnue', () async {
    await expectLater(
      construire(Role.greffier)(99),
      refusAvecCode('passeur_introuvable'),
    );
  });

  test('refuse un passeur, même propriétaire (test de refus)', () async {
    await expectLater(construire(Role.passeur)(1), throwsA(isA<AccesRefuse>()));
    expect((await repository.lire(1))?.souffleActuel, 0);
  });
}
