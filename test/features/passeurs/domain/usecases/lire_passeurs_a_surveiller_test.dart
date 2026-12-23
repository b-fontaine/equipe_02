// Tests du cas d'usage LirePasseursASurveiller : les épuisés et ceux qui vont changer de rang.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/surveillance.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/lire_passeurs_a_surveiller.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  Passeur passeur(
    int id,
    String pseudonyme, {
    int souffle = 30,
    int renom = 0,
    int rang = 1,
  }) => Passeur(
    id: id,
    pseudonyme: pseudonyme,
    voie: Voie.veneur,
    rang: rang,
    renom: renom,
    souffleActuel: souffle,
  );

  test('un registre sans cas particulier n’a rien à surveiller', () async {
    final lire = LirePasseursASurveiller(
      FaussePasseursRepository([passeur(1, 'Corbeau-gris', renom: 10)]),
    );

    final surveillance = await lire();

    expect(surveillance.epuises, isEmpty);
    expect(surveillance.proches, isEmpty);
    expect(surveillance.estVide, isTrue);
  });

  test('liste les passeurs épuisés (souffle à 0)', () async {
    final lire = LirePasseursASurveiller(
      FaussePasseursRepository([
        passeur(1, 'Corbeau-gris', souffle: 0),
        passeur(2, 'Brume-07', souffle: 1),
      ]),
    );

    final surveillance = await lire();

    expect(surveillance.epuises.map((p) => p.pseudonyme), ['Corbeau-gris']);
  });

  test('liste ceux qui sont à 20 de renom ou moins du prochain rang', () async {
    final lire = LirePasseursASurveiller(
      FaussePasseursRepository([
        passeur(1, 'Corbeau-gris', renom: 85),
        passeur(2, 'Brume-07', renom: 79),
        passeur(3, 'Zéphyr-03', renom: 295, rang: 2),
        passeur(4, 'Aube-01', renom: 1200, rang: 5),
      ]),
    );

    final surveillance = await lire();

    expect(surveillance.proches, [
      PasseurProche(
        passeur: passeur(1, 'Corbeau-gris', renom: 85),
        renomRestant: 15,
      ),
      PasseurProche(
        passeur: passeur(3, 'Zéphyr-03', renom: 295, rang: 2),
        renomRestant: 5,
      ),
    ]);
  });

  test(
    'un passeur épuisé et proche d’un rang figure dans les deux listes',
    () async {
      final lire = LirePasseursASurveiller(
        FaussePasseursRepository([
          passeur(1, 'Corbeau-gris', souffle: 0, renom: 90),
        ]),
      );

      final surveillance = await lire();

      expect(surveillance.epuises, hasLength(1));
      expect(surveillance.proches, hasLength(1));
      expect(surveillance.estVide, isFalse);
    },
  );
}
