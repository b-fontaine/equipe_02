// Tests du cas d'usage OuvrirRoute : une route porte nature, péril, usure et renom promis.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/erreur_metier.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/nature_peril.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/usecases/ouvrir_route.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  late FausseRoutesRepository repository;
  late OuvrirRoute ouvrir;

  setUp(() {
    repository = FausseRoutesRepository();
    ouvrir = OuvrirRoute(
      repository,
      UtilisateurCourantSimule(role: Role.greffier),
    );
  });

  Matcher refusAvecCode(String code) =>
      throwsA(isA<ErreurMetier>().having((e) => e.code, 'code', code));

  test('ouvre une route avec ses quatre caractéristiques', () async {
    final route = await ouvrir(
      nature: NaturePeril.bete,
      peril: 17,
      usure: 3,
      renomPromis: 20,
    );

    expect(route.id, isNotNull);
    expect(route.nature, NaturePeril.bete);
    expect(route.peril, 17);
    expect(route.usure, 3);
    expect(route.renomPromis, 20);
    expect(repository.enregistrees, [route]);
  });

  test('accepte une route sans usure ni renom promis', () async {
    final route = await ouvrir(
      nature: NaturePeril.mirage,
      peril: 1,
      usure: 0,
      renomPromis: 0,
    );

    expect(route.usure, 0);
    expect(route.renomPromis, 0);
  });

  test('refuse un péril inférieur à 1', () async {
    await expectLater(
      ouvrir(nature: NaturePeril.terrain, peril: 0, usure: 1, renomPromis: 1),
      refusAvecCode('peril_invalide'),
    );
    expect(repository.enregistrees, isEmpty);
  });

  test('refuse une usure négative', () async {
    await expectLater(
      ouvrir(nature: NaturePeril.terrain, peril: 5, usure: -1, renomPromis: 1),
      refusAvecCode('usure_invalide'),
    );
    expect(repository.enregistrees, isEmpty);
  });

  test('refuse un renom promis négatif', () async {
    await expectLater(
      ouvrir(nature: NaturePeril.terrain, peril: 5, usure: 1, renomPromis: -1),
      refusAvecCode('renom_promis_invalide'),
    );
    expect(repository.enregistrees, isEmpty);
  });

  test('refuse un passeur et n’enregistre rien (test de refus)', () async {
    final parUnPasseur = OuvrirRoute(
      repository,
      UtilisateurCourantSimule(role: Role.passeur),
    );

    await expectLater(
      parUnPasseur(
        nature: NaturePeril.faction,
        peril: 10,
        usure: 2,
        renomPromis: 8,
      ),
      throwsA(isA<AccesRefuse>()),
    );
    expect(repository.enregistrees, isEmpty);
  });
}
