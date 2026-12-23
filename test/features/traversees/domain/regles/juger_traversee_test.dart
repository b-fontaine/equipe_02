// Tests de la règle 3 du jugement : total (éclat + aptitude de la voie + rang) et passage tenu ou rompu.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/erreur_metier.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/nature_peril.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/route_brume.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/issue_traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/jugement.dart';
import 'package:projet_fil_rouge/features/traversees/domain/regles/aptitude.dart';
import 'package:projet_fil_rouge/features/traversees/domain/regles/juger_traversee.dart';

Passeur unPasseur(Voie voie, {int rang = 1}) => Passeur(
  id: 1,
  pseudonyme: 'Corbeau-gris',
  voie: voie,
  rang: rang,
  renom: 0,
  souffleActuel: 30,
);

RouteBrume uneRoute(NaturePeril nature, int peril) =>
    RouteBrume(id: 1, nature: nature, peril: peril, usure: 3, renomPromis: 20);

void main() {
  group('aptitude de la voie selon la nature du péril', () {
    // Chaque voie excelle (5) dans une nature ; ses autres aptitudes valent 0 ou 1.
    const attendu = {
      Voie.veneur: {
        NaturePeril.bete: 5,
        NaturePeril.terrain: 1,
        NaturePeril.mirage: 0,
        NaturePeril.faction: 0,
      },
      Voie.pisteur: {
        NaturePeril.bete: 1,
        NaturePeril.terrain: 5,
        NaturePeril.mirage: 0,
        NaturePeril.faction: 0,
      },
      Voie.lanternier: {
        NaturePeril.bete: 0,
        NaturePeril.terrain: 1,
        NaturePeril.mirage: 5,
        NaturePeril.faction: 1,
      },
      Voie.heraut: {
        NaturePeril.bete: 1,
        NaturePeril.terrain: 0,
        NaturePeril.mirage: 1,
        NaturePeril.faction: 5,
      },
    };
    for (final MapEntry(key: voie, value: aptitudes) in attendu.entries) {
      for (final MapEntry(key: nature, value: valeur) in aptitudes.entries) {
        test('${voie.name} face à ${nature.name} : $valeur', () {
          expect(aptitudePour(voie, nature), valeur);
        });
      }
    }
  });

  group('cas d’acceptation de la règle 3', () {
    test('veneur de rang 1, bête de péril 17, éclat 11 : total 17, tenu', () {
      final jugement = jugerTraversee(
        passeur: unPasseur(Voie.veneur),
        route: uneRoute(NaturePeril.bete, 17),
        eclat: 11,
      );

      expect(jugement.total, 17);
      expect(jugement.issue, IssueTraversee.tenue);
    });

    test('même passeur, même route, éclat 10 : total 16, rompu', () {
      final jugement = jugerTraversee(
        passeur: unPasseur(Voie.veneur),
        route: uneRoute(NaturePeril.bete, 17),
        eclat: 10,
      );

      expect(jugement.total, 16);
      expect(jugement.issue, IssueTraversee.rompue);
    });

    test(
      'héraut de rang 1, faction de péril 10, éclat 10 : total 16, tenu',
      () {
        final jugement = jugerTraversee(
          passeur: unPasseur(Voie.heraut),
          route: uneRoute(NaturePeril.faction, 10),
          eclat: 10,
        );

        expect(jugement.total, 16);
        expect(jugement.issue, IssueTraversee.tenue);
      },
    );
  });

  test('le rang s’ajoute au total', () {
    final jugement = jugerTraversee(
      passeur: unPasseur(Voie.pisteur, rang: 3),
      route: uneRoute(NaturePeril.terrain, 30),
      eclat: 12,
    );

    expect(jugement.total, 12 + 5 + 3);
  });

  test('un total égal au péril tient le passage', () {
    final jugement = jugerTraversee(
      passeur: unPasseur(Voie.lanternier),
      route: uneRoute(NaturePeril.mirage, 16),
      eclat: 10,
    );

    expect(jugement.total, 16);
    expect(jugement.issue, IssueTraversee.tenue);
  });

  test('le jugement est le même à chaque appel : même lune, même jugement', () {
    final passeur = unPasseur(Voie.veneur);
    final route = uneRoute(NaturePeril.bete, 17);

    expect(
      jugerTraversee(passeur: passeur, route: route, eclat: 11),
      jugerTraversee(passeur: passeur, route: route, eclat: 11),
    );
  });

  group('règle 2 : l’éclat est un entier de 1 à 20', () {
    for (final eclat in [-3, 0, 21, 100]) {
      test('refuse un éclat de $eclat avec le code eclat_invalide', () {
        expect(
          () => jugerTraversee(
            passeur: unPasseur(Voie.veneur),
            route: uneRoute(NaturePeril.bete, 17),
            eclat: eclat,
          ),
          throwsA(
            isA<ErreurMetier>().having((e) => e.code, 'code', 'eclat_invalide'),
          ),
        );
      });
    }

    for (final eclat in [1, 2, 19, 20]) {
      test('accepte un éclat de $eclat', () {
        expect(
          () => jugerTraversee(
            passeur: unPasseur(Voie.veneur),
            route: uneRoute(NaturePeril.bete, 17),
            eclat: eclat,
          ),
          returnsNormally,
        );
      });
    }
  });

  group('règle 2 : les lunes franches décident de l’issue', () {
    test('un éclat de 20 tient toujours le passage, même sous le péril', () {
      final jugement = jugerTraversee(
        passeur: unPasseur(Voie.veneur),
        route: uneRoute(NaturePeril.bete, 50),
        eclat: 20,
      );

      expect(jugement.total, 26);
      expect(jugement.issue, IssueTraversee.tenuePleineLune);
    });

    test(
      'un éclat de 1 rompt toujours le passage, même au-dessus du péril',
      () {
        final jugement = jugerTraversee(
          passeur: unPasseur(Voie.veneur),
          route: uneRoute(NaturePeril.bete, 3),
          eclat: 1,
        );

        expect(jugement.total, 7);
        expect(jugement.issue, IssueTraversee.rompueLuneNoire);
      },
    );

    test('un éclat de 19 suit la règle du total : rompu sous le péril', () {
      final jugement = jugerTraversee(
        passeur: unPasseur(Voie.veneur),
        route: uneRoute(NaturePeril.bete, 50),
        eclat: 19,
      );

      expect(jugement.issue, IssueTraversee.rompue);
    });

    test('un éclat de 2 suit la règle du total : tenu au-dessus du péril', () {
      final jugement = jugerTraversee(
        passeur: unPasseur(Voie.veneur),
        route: uneRoute(NaturePeril.bete, 3),
        eclat: 2,
      );

      expect(jugement.issue, IssueTraversee.tenue);
    });

    test('les deux lunes franches comptent comme tenue ou rompue', () {
      expect(IssueTraversee.tenuePleineLune.estTenue, isTrue);
      expect(IssueTraversee.rompueLuneNoire.estTenue, isFalse);
      expect(IssueTraversee.depuisCode('tenue_pleine_lune'), isNotNull);
      expect(IssueTraversee.depuisCode('rompue_lune_noire'), isNotNull);
    });
  });

  group('règle 1 : un passeur épuisé ne peut pas être jugé', () {
    final epuise = unPasseur(Voie.veneur).copyWith(souffleActuel: 0);

    test('refuse avec le code passeur_epuise', () {
      expect(
        () => jugerTraversee(
          passeur: epuise,
          route: uneRoute(NaturePeril.bete, 17),
          eclat: 11,
        ),
        throwsA(
          isA<ErreurMetier>().having((e) => e.code, 'code', 'passeur_epuise'),
        ),
      );
    });

    test('le refus pour épuisement passe avant le contrôle de l’éclat', () {
      expect(
        () => jugerTraversee(
          passeur: epuise,
          route: uneRoute(NaturePeril.bete, 17),
          eclat: 25,
        ),
        throwsA(
          isA<ErreurMetier>().having((e) => e.code, 'code', 'passeur_epuise'),
        ),
      );
    });

    test('un passeur à 1 de souffle peut encore être jugé', () {
      final jugement = jugerTraversee(
        passeur: unPasseur(Voie.veneur).copyWith(souffleActuel: 1),
        route: uneRoute(NaturePeril.bete, 17),
        eclat: 11,
      );

      expect(jugement.issue, IssueTraversee.tenue);
    });
  });

  group('règle 4 : l’usure du souffle, avec un plancher à 0', () {
    Jugement juger({
      required int souffle,
      required int usure,
      required int eclat,
      int peril = 17,
    }) => jugerTraversee(
      passeur: unPasseur(Voie.veneur).copyWith(souffleActuel: souffle),
      route: RouteBrume(
        id: 1,
        nature: NaturePeril.bete,
        peril: peril,
        usure: usure,
        renomPromis: 20,
      ),
      eclat: eclat,
    );

    test('un passage tenu ne coûte aucun souffle', () {
      final jugement = juger(souffle: 30, usure: 3, eclat: 11);

      expect(jugement.soufflePerdu, 0);
      expect(jugement.passeurApres.souffleActuel, 30);
    });

    test('une pleine lune ne coûte aucun souffle', () {
      final jugement = juger(souffle: 30, usure: 3, eclat: 20, peril: 99);

      expect(jugement.soufflePerdu, 0);
      expect(jugement.passeurApres.souffleActuel, 30);
    });

    test('un passage rompu coûte l’usure de la route', () {
      final jugement = juger(souffle: 30, usure: 3, eclat: 10);

      expect(jugement.issue, IssueTraversee.rompue);
      expect(jugement.soufflePerdu, 3);
      expect(jugement.passeurApres.souffleActuel, 27);
    });

    test('une lune noire coûte le double de l’usure', () {
      final jugement = juger(souffle: 30, usure: 3, eclat: 1, peril: 2);

      expect(jugement.issue, IssueTraversee.rompueLuneNoire);
      expect(jugement.soufflePerdu, 6);
      expect(jugement.passeurApres.souffleActuel, 24);
    });

    test('le souffle ne descend pas sous 0 : la perte est plafonnée', () {
      final jugement = juger(souffle: 2, usure: 3, eclat: 10);

      expect(jugement.soufflePerdu, 2);
      expect(jugement.passeurApres.souffleActuel, 0);
    });

    test('une lune noire plafonne aussi la perte au souffle restant', () {
      final jugement = juger(souffle: 5, usure: 3, eclat: 1, peril: 2);

      expect(jugement.soufflePerdu, 5);
      expect(jugement.passeurApres.souffleActuel, 0);
    });

    test('une route sans usure ne coûte rien, même rompue', () {
      final jugement = juger(souffle: 30, usure: 0, eclat: 10);

      expect(jugement.soufflePerdu, 0);
      expect(jugement.passeurApres.souffleActuel, 30);
    });

    test('le passeur garde sa voie, son rang et son identifiant', () {
      final jugement = juger(souffle: 30, usure: 3, eclat: 10);

      expect(jugement.passeurApres.id, 1);
      expect(jugement.passeurApres.voie, Voie.veneur);
      expect(jugement.passeurApres.rang, 1);
    });
  });
}
