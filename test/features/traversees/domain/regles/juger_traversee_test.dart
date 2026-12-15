// Tests unitaires de la règle pure jugerTraversee (sous-règle 3 : aptitude, total et passage).
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/issue_traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/nature_peril.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/route_brume.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/traversees/domain/regles/juger_traversee.dart';

Passeur _passeur(Voie voie, {int rang = 1}) => Passeur(
  nom: 'Passeur-Test',
  voie: voie,
  rang: rang,
  renom: 0,
  souffleActuel: voie.souffleMaximum(rang),
  proprietaire: 'pseudo-demo-1',
);

RouteBrume _route(NaturePeril nature, {required int peril}) => RouteBrume(
  titre: 'Route-Test',
  nature: nature,
  peril: peril,
  usure: 6,
  renomPromis: 100,
);

void main() {
  group('Aptitudes des quatre voies', () {
    const casAptitudes = [
      // veneur : bete 5, terrain 1, mirage 0, faction 0
      (voie: Voie.veneur, nature: NaturePeril.bete, attendu: 5),
      (voie: Voie.veneur, nature: NaturePeril.terrain, attendu: 1),
      (voie: Voie.veneur, nature: NaturePeril.mirage, attendu: 0),
      (voie: Voie.veneur, nature: NaturePeril.faction, attendu: 0),
      // pisteur : bete 1, terrain 5, mirage 0, faction 0
      (voie: Voie.pisteur, nature: NaturePeril.bete, attendu: 1),
      (voie: Voie.pisteur, nature: NaturePeril.terrain, attendu: 5),
      (voie: Voie.pisteur, nature: NaturePeril.mirage, attendu: 0),
      (voie: Voie.pisteur, nature: NaturePeril.faction, attendu: 0),
      // lanternier : bete 0, terrain 1, mirage 5, faction 1
      (voie: Voie.lanternier, nature: NaturePeril.bete, attendu: 0),
      (voie: Voie.lanternier, nature: NaturePeril.terrain, attendu: 1),
      (voie: Voie.lanternier, nature: NaturePeril.mirage, attendu: 5),
      (voie: Voie.lanternier, nature: NaturePeril.faction, attendu: 1),
      // heraut : bete 1, terrain 0, mirage 1, faction 5
      (voie: Voie.heraut, nature: NaturePeril.bete, attendu: 1),
      (voie: Voie.heraut, nature: NaturePeril.terrain, attendu: 0),
      (voie: Voie.heraut, nature: NaturePeril.mirage, attendu: 1),
      (voie: Voie.heraut, nature: NaturePeril.faction, attendu: 5),
    ];

    for (final c in casAptitudes) {
      test(
        '${c.voie.name} face à ${c.nature.name} a une aptitude de ${c.attendu}',
        () {
          expect(c.voie.aptitudePour(c.nature), c.attendu);
        },
      );
    }
  });

  group('jugerTraversee — règle 3 (total et passage tenu/rompu)', () {
    test('veneur rang 1, route bete péril 17, éclat 11 : total 17, tenue', () {
      final resultat = jugerTraversee(
        _passeur(Voie.veneur, rang: 1),
        _route(NaturePeril.bete, peril: 17),
        11,
      );

      expect(resultat.total, 17);
      expect(resultat.issue, IssueTraversee.tenue);
    });

    test('veneur rang 1, route bete péril 17, éclat 10 : total 16, rompue', () {
      final resultat = jugerTraversee(
        _passeur(Voie.veneur, rang: 1),
        _route(NaturePeril.bete, peril: 17),
        10,
      );

      expect(resultat.total, 16);
      expect(resultat.issue, IssueTraversee.rompue);
    });

    test(
      'héraut rang 1, route faction péril 10, éclat 10 : total 16, tenue',
      () {
        final resultat = jugerTraversee(
          _passeur(Voie.heraut, rang: 1),
          _route(NaturePeril.faction, peril: 10),
          10,
        );

        expect(resultat.total, 16);
        expect(resultat.issue, IssueTraversee.tenue);
      },
    );

    test('même lune, même jugement : deux appels donnent le même résultat', () {
      final passeur = _passeur(Voie.pisteur, rang: 3);
      final route = _route(NaturePeril.terrain, peril: 15);

      final premier = jugerTraversee(passeur, route, 7);
      final second = jugerTraversee(passeur, route, 7);

      expect(premier, second);
      expect(premier.total, 15);
      expect(premier.issue, IssueTraversee.tenue);
    });
  });

  group('jugerTraversee — règles 1 à 6 complètes', () {
    test('cas 1 : tenue, +100 renom, passage rang 1 -> 2, souffle 40/40', () {
      final resultat = jugerTraversee(
        _passeur(Voie.veneur, rang: 1),
        _route(NaturePeril.bete, peril: 17),
        11,
      );

      expect(resultat.issue, IssueTraversee.tenue);
      expect(resultat.soufflePerdu, 0);
      expect(resultat.renomGagne, 100);
      expect(resultat.rangAvant, 1);
      expect(resultat.rangApres, 2);
      expect(resultat.passeurApres.renom, 100);
      expect(resultat.passeurApres.rang, 2);
      expect(resultat.passeurApres.souffleActuel, 40);
      expect(resultat.passeurApres.souffleMaximum, 40);
    });

    test('cas 2 : rompue, -6 souffle (24/30), +25 renom, reste rang 1', () {
      final resultat = jugerTraversee(
        _passeur(Voie.veneur, rang: 1),
        _route(NaturePeril.bete, peril: 17),
        10,
      );

      expect(resultat.issue, IssueTraversee.rompue);
      expect(resultat.soufflePerdu, 6);
      expect(resultat.renomGagne, 25);
      expect(resultat.passeurApres.souffleActuel, 24);
      expect(resultat.passeurApres.renom, 25);
      expect(resultat.passeurApres.rang, 1);
    });

    test(
      'cas 3 : lune noire (éclat 1), double usure 12, renom 1025, rang 5',
      () {
        const passeur = Passeur(
          nom: 'Veneur-5',
          voie: Voie.veneur,
          rang: 5,
          renom: 1000,
          souffleActuel: 70,
          proprietaire: 'pseudo-demo-1',
        );
        final resultat = jugerTraversee(
          passeur,
          _route(NaturePeril.bete, peril: 5),
          1,
        );

        expect(resultat.total, 11);
        expect(resultat.issue, IssueTraversee.rompueLuneNoire);
        expect(resultat.soufflePerdu, 12);
        expect(resultat.passeurApres.souffleActuel, 58);
        expect(resultat.passeurApres.renom, 1025);
        expect(resultat.passeurApres.rang, 5);
      },
    );

    test(
      'cas 4 : pleine cendrelune (éclat 20), renom 150, rang 2, souffle 22/22',
      () {
        const route = RouteBrume(
          titre: 'Route-40',
          nature: NaturePeril.bete,
          peril: 40,
          usure: 8,
          renomPromis: 100,
        );
        final resultat = jugerTraversee(_passeur(Voie.lanternier), route, 20);

        expect(resultat.total, 21);
        expect(resultat.issue, IssueTraversee.tenuePleineLune);
        expect(resultat.soufflePerdu, 0);
        expect(resultat.renomGagne, 150);
        expect(resultat.passeurApres.rang, 2);
        expect(resultat.passeurApres.souffleActuel, 22);
        expect(resultat.passeurApres.souffleMaximum, 22);
      },
    );

    test(
      'cas 5 : plancher à 0 de souffle (épuisé), perte réelle 5, +25 renom',
      () {
        const passeur = Passeur(
          nom: 'Pisteur-1',
          voie: Voie.pisteur,
          rang: 1,
          renom: 0,
          souffleActuel: 5,
          proprietaire: 'pseudo-demo-2',
        );
        final resultat = jugerTraversee(
          passeur,
          _route(NaturePeril.terrain, peril: 10),
          3,
        );

        expect(resultat.total, 9);
        expect(resultat.issue, IssueTraversee.rompue);
        expect(resultat.soufflePerdu, 5);
        expect(resultat.passeurApres.souffleActuel, 0);
        expect(resultat.passeurApres.renom, 25);
        expect(resultat.passeurApres.rang, 1);
      },
    );

    test(
      'cas 6 : passeur à 0 de souffle refuse le jugement (passeur_epuise)',
      () {
        const passeur = Passeur(
          nom: 'Pisteur-Epuise',
          voie: Voie.pisteur,
          rang: 1,
          renom: 25,
          souffleActuel: 0,
          proprietaire: 'pseudo-demo-2',
        );

        expect(
          () => jugerTraversee(
            passeur,
            _route(NaturePeril.terrain, peril: 10),
            12,
          ),
          throwsA(
            isA<JugementRefuse>().having(
              (e) => e.code,
              'code',
              'passeur_epuise',
            ),
          ),
        );
      },
    );

    test('cas 7 : double montée de rang (1 -> 3), souffle 40/40', () {
      const passeur = Passeur(
        nom: 'Heraut-1',
        voie: Voie.heraut,
        rang: 1,
        renom: 50,
        souffleActuel: 24,
        proprietaire: 'pseudo-demo-4',
      );
      const route = RouteBrume(
        titre: 'Route-Faction',
        nature: NaturePeril.faction,
        peril: 10,
        usure: 4,
        renomPromis: 400,
      );
      final resultat = jugerTraversee(passeur, route, 10);

      expect(resultat.total, 16);
      expect(resultat.issue, IssueTraversee.tenue);
      expect(resultat.passeurApres.renom, 450);
      expect(resultat.passeurApres.rang, 3);
      expect(resultat.passeurApres.souffleMaximum, 40);
      expect(resultat.passeurApres.souffleActuel, 40);
    });

    test('éclat hors 1..20 refuse le jugement (eclat_invalide)', () {
      expect(
        () => jugerTraversee(
          _passeur(Voie.veneur),
          _route(NaturePeril.bete, peril: 10),
          0,
        ),
        throwsA(
          isA<JugementRefuse>().having((e) => e.code, 'code', 'eclat_invalide'),
        ),
      );
    });
  });

  group('jugerTraversee — règles 1 à 6 complètes', () {
    test('cas 1 : tenue, +100 renom, passage rang 1 -> 2, souffle 40/40', () {
      final resultat = jugerTraversee(
        _passeur(Voie.veneur, rang: 1),
        _route(NaturePeril.bete, peril: 17),
        11,
      );

      expect(resultat.issue, IssueTraversee.tenue);
      expect(resultat.soufflePerdu, 0);
      expect(resultat.renomGagne, 100);
      expect(resultat.rangAvant, 1);
      expect(resultat.rangApres, 2);
      expect(resultat.passeurApres.renom, 100);
      expect(resultat.passeurApres.rang, 2);
      expect(resultat.passeurApres.souffleActuel, 40);
      expect(resultat.passeurApres.souffleMaximum, 40);
    });

    test('cas 2 : rompue, -6 souffle (24/30), +25 renom, reste rang 1', () {
      final resultat = jugerTraversee(
        _passeur(Voie.veneur, rang: 1),
        _route(NaturePeril.bete, peril: 17),
        10,
      );

      expect(resultat.issue, IssueTraversee.rompue);
      expect(resultat.soufflePerdu, 6);
      expect(resultat.renomGagne, 25);
      expect(resultat.passeurApres.souffleActuel, 24);
      expect(resultat.passeurApres.renom, 25);
      expect(resultat.passeurApres.rang, 1);
    });

    test(
      'cas 3 : lune noire (éclat 1), double usure 12, renom 1025, rang 5',
      () {
        const passeur = Passeur(
          nom: 'Veneur-5',
          voie: Voie.veneur,
          rang: 5,
          renom: 1000,
          souffleActuel: 70,
          proprietaire: 'pseudo-demo-1',
        );
        final resultat = jugerTraversee(
          passeur,
          _route(NaturePeril.bete, peril: 5),
          1,
        );

        expect(resultat.total, 11);
        expect(resultat.issue, IssueTraversee.rompueLuneNoire);
        expect(resultat.soufflePerdu, 12);
        expect(resultat.passeurApres.souffleActuel, 58);
        expect(resultat.passeurApres.renom, 1025);
        expect(resultat.passeurApres.rang, 5);
      },
    );

    test(
      'cas 4 : pleine cendrelune (éclat 20), renom 150, rang 2, souffle 22/22',
      () {
        const route = RouteBrume(
          titre: 'Route-40',
          nature: NaturePeril.bete,
          peril: 40,
          usure: 8,
          renomPromis: 100,
        );
        final resultat = jugerTraversee(_passeur(Voie.lanternier), route, 20);

        expect(resultat.total, 21);
        expect(resultat.issue, IssueTraversee.tenuePleineLune);
        expect(resultat.soufflePerdu, 0);
        expect(resultat.renomGagne, 150);
        expect(resultat.passeurApres.rang, 2);
        expect(resultat.passeurApres.souffleActuel, 22);
        expect(resultat.passeurApres.souffleMaximum, 22);
      },
    );

    test(
      'cas 5 : plancher à 0 de souffle (épuisé), perte réelle 5, +25 renom',
      () {
        const passeur = Passeur(
          nom: 'Pisteur-1',
          voie: Voie.pisteur,
          rang: 1,
          renom: 0,
          souffleActuel: 5,
          proprietaire: 'pseudo-demo-2',
        );
        final resultat = jugerTraversee(
          passeur,
          _route(NaturePeril.terrain, peril: 10),
          3,
        );

        expect(resultat.total, 9);
        expect(resultat.issue, IssueTraversee.rompue);
        expect(resultat.soufflePerdu, 5);
        expect(resultat.passeurApres.souffleActuel, 0);
        expect(resultat.passeurApres.renom, 25);
        expect(resultat.passeurApres.rang, 1);
      },
    );

    test(
      'cas 6 : passeur à 0 de souffle refuse le jugement (passeur_epuise)',
      () {
        const passeur = Passeur(
          nom: 'Pisteur-Epuise',
          voie: Voie.pisteur,
          rang: 1,
          renom: 25,
          souffleActuel: 0,
          proprietaire: 'pseudo-demo-2',
        );

        expect(
          () => jugerTraversee(
            passeur,
            _route(NaturePeril.terrain, peril: 10),
            12,
          ),
          throwsA(
            isA<JugementRefuse>().having(
              (e) => e.code,
              'code',
              'passeur_epuise',
            ),
          ),
        );
      },
    );

    test('cas 7 : double montée de rang (1 -> 3), souffle 40/40', () {
      const passeur = Passeur(
        nom: 'Heraut-1',
        voie: Voie.heraut,
        rang: 1,
        renom: 50,
        souffleActuel: 24,
        proprietaire: 'pseudo-demo-4',
      );
      const route = RouteBrume(
        titre: 'Route-Faction',
        nature: NaturePeril.faction,
        peril: 10,
        usure: 4,
        renomPromis: 400,
      );
      final resultat = jugerTraversee(passeur, route, 10);

      expect(resultat.total, 16);
      expect(resultat.issue, IssueTraversee.tenue);
      expect(resultat.passeurApres.renom, 450);
      expect(resultat.passeurApres.rang, 3);
      expect(resultat.passeurApres.souffleMaximum, 40);
      expect(resultat.passeurApres.souffleActuel, 40);
    });

    test('éclat hors 1..20 refuse le jugement (eclat_invalide)', () {
      expect(
        () => jugerTraversee(
          _passeur(Voie.veneur),
          _route(NaturePeril.bete, peril: 10),
          0,
        ),
        throwsA(
          isA<JugementRefuse>().having((e) => e.code, 'code', 'eclat_invalide'),
        ),
      );
    });
  });
}
