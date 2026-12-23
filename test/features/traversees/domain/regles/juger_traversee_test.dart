// Tests de la règle 3 du jugement : total (éclat + aptitude de la voie + rang) et passage tenu ou rompu.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/nature_peril.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/route_brume.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/issue_traversee.dart';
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
}
