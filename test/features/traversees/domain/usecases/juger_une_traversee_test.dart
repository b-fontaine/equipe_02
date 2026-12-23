// Tests du cas d'usage JugerUneTraversee : lit le passeur et la route, juge, enregistre la traversée.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/erreur_metier.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/nature_peril.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/route_brume.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/issue_traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/juger_une_traversee.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  const veneur = Passeur(
    id: 1,
    pseudonyme: 'Corbeau-gris',
    voie: Voie.veneur,
    rang: 1,
    renom: 0,
    souffleActuel: 30,
  );
  const route = RouteBrume(
    id: 7,
    nature: NaturePeril.bete,
    peril: 17,
    usure: 3,
    renomPromis: 20,
  );
  final instant = DateTime.utc(2026, 12, 23, 9);
  late FaussePasseursRepository passeurs;
  late FausseTraverseesRepository traversees;

  setUp(() {
    passeurs = FaussePasseursRepository([veneur]);
    traversees = FausseTraverseesRepository(passeurs);
  });

  JugerUneTraversee construire(Role role) => JugerUneTraversee(
    passeurs: passeurs,
    routes: FausseRoutesRepository([route]),
    traversees: traversees,
    utilisateur: UtilisateurCourantSimule(role: role),
    horloge: FausseHorloge(instant),
  );

  Matcher refusAvecCode(String code) =>
      throwsA(isA<ErreurMetier>().having((e) => e.code, 'code', code));

  test(
    'juge la traversée et l’enregistre avec son total et son issue',
    () async {
      final traversee = await construire(Role.greffier)(
        passeurId: 1,
        routeId: 7,
        eclat: 11,
      );

      expect(traversee.id, isNotNull);
      expect(traversee.passeurId, 1);
      expect(traversee.routeId, 7);
      expect(traversee.eclat, 11);
      expect(traversee.total, 17);
      expect(traversee.issue, IssueTraversee.tenue);
      expect(traversees.enregistrees, [traversee]);
    },
  );

  test('date la traversée avec l’horloge injectée, en UTC', () async {
    final traversee = await construire(Role.greffier)(
      passeurId: 1,
      routeId: 7,
      eclat: 10,
    );

    expect(traversee.jugeLe, instant);
    expect(traversee.issue, IssueTraversee.rompue);
  });

  test('refuse un passeur et n’enregistre rien (test de refus)', () async {
    await expectLater(
      construire(Role.passeur)(passeurId: 1, routeId: 7, eclat: 11),
      throwsA(isA<AccesRefuse>()),
    );
    expect(traversees.enregistrees, isEmpty);
  });

  test('enregistre le renom gagné et met le renom du passeur à jour', () async {
    final traversee = await construire(Role.greffier)(
      passeurId: 1,
      routeId: 7,
      eclat: 11,
    );

    expect(traversee.renomGagne, 20);
    expect(traversee.rangAvant, 1);
    expect(traversee.rangApres, 1);
    expect((await passeurs.lire(1))?.renom, 20);
  });

  test(
    'un changement de rang est gardé dans la traversée et dans la fiche',
    () async {
      passeurs = FaussePasseursRepository([veneur.copyWith(renom: 90)]);
      traversees = FausseTraverseesRepository(passeurs);

      final traversee = await construire(Role.greffier)(
        passeurId: 1,
        routeId: 7,
        eclat: 11,
      );

      expect(traversee.rangAvant, 1);
      expect(traversee.rangApres, 2);
      final relu = await passeurs.lire(1);
      expect(relu?.rang, 2);
      expect(relu?.renom, 110);
      expect(relu?.souffleActuel, 40);
    },
  );

  test('un passage rompu use le souffle du passeur enregistré', () async {
    final traversee = await construire(Role.greffier)(
      passeurId: 1,
      routeId: 7,
      eclat: 10,
    );

    expect(traversee.soufflePerdu, 3);
    expect((await passeurs.lire(1))?.souffleActuel, 27);
  });

  test(
    'un passeur usé jusqu’à 0 est épuisé et ne peut plus être jugé',
    () async {
      passeurs = FaussePasseursRepository([veneur.copyWith(souffleActuel: 2)]);
      traversees = FausseTraverseesRepository(passeurs);
      final jugeur = construire(Role.greffier);

      final traversee = await jugeur(passeurId: 1, routeId: 7, eclat: 10);

      expect(traversee.soufflePerdu, 2);
      expect((await passeurs.lire(1))?.souffleActuel, 0);
      await expectLater(
        jugeur(passeurId: 1, routeId: 7, eclat: 15),
        refusAvecCode('passeur_epuise'),
      );
      expect(traversees.enregistrees, hasLength(1));
    },
  );

  test('refuse un passeur épuisé sans rien enregistrer', () async {
    passeurs = FaussePasseursRepository([veneur.copyWith(souffleActuel: 0)]);
    traversees = FausseTraverseesRepository(passeurs);

    await expectLater(
      construire(Role.greffier)(passeurId: 1, routeId: 7, eclat: 11),
      refusAvecCode('passeur_epuise'),
    );
    expect(traversees.enregistrees, isEmpty);
  });

  test('refuse un éclat invalide sans rien enregistrer', () async {
    for (final eclat in [0, 21]) {
      await expectLater(
        construire(Role.greffier)(passeurId: 1, routeId: 7, eclat: eclat),
        refusAvecCode('eclat_invalide'),
      );
    }
    expect(traversees.enregistrees, isEmpty);
  });

  test('enregistre la pleine lune comme un passage tenu', () async {
    final traversee = await construire(Role.greffier)(
      passeurId: 1,
      routeId: 7,
      eclat: 20,
    );

    expect(traversee.issue, IssueTraversee.tenuePleineLune);
    expect(traversees.enregistrees, [traversee]);
  });

  test('enregistre la lune noire comme un passage rompu', () async {
    final traversee = await construire(Role.greffier)(
      passeurId: 1,
      routeId: 7,
      eclat: 1,
    );

    expect(traversee.issue, IssueTraversee.rompueLuneNoire);
  });

  test('refuse un passeur inconnu', () async {
    await expectLater(
      construire(Role.greffier)(passeurId: 99, routeId: 7, eclat: 11),
      refusAvecCode('passeur_introuvable'),
    );
    expect(traversees.enregistrees, isEmpty);
  });

  test('refuse une route inconnue', () async {
    await expectLater(
      construire(Role.greffier)(passeurId: 1, routeId: 99, eclat: 11),
      refusAvecCode('route_introuvable'),
    );
    expect(traversees.enregistrees, isEmpty);
  });
}
